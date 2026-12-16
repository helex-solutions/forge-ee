<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:mif="urn:hl7-org:v3/mif" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:msxsl="urn:schemas-microsoft-com:xslt" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">
	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
	<xsl:key name="AnalysisKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']/urn:entry/urn:procedure/urn:code/@code" use="."/>
	<xsl:key name="ParamKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']/urn:entry/urn:procedure/urn:entryRelationship/urn:observation[not(urn:code/@code = 'ANA')]/urn:code/@code" use="."/>
	<xsl:key name="ParamKeyVana" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']/urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code" use="."/>
	<xsl:key name="TimeKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']/urn:entry/urn:procedure/urn:effectiveTime/@value" use="."/>
	<xsl:variable name="documentVersion" select="substring(/urn:ClinicalDocument/urn:templateId/@extension, string-length(/urn:ClinicalDocument/urn:templateId/@extension), 1)"/>
	<xsl:decimal-format name="kmi" decimal-separator="." grouping-separator=" "/>
	<xsl:template name="root" match="/urn:ClinicalDocument">
		<xsl:call-template name="TSK"/>
	</xsl:template>
	<xsl:template name="TSK">
		<xsl:if test="system-property('xsl:vendor') = 'Microsoft'">
			<xsl:text disable-output-escaping="yes"><![CDATA[
          <!DOCTYPE html>
        ]]></xsl:text>
		</xsl:if>
		<html>
			<head>
				<xsl:choose>
					<xsl:when test="urn:code/@code = '85'">
						<title>TSK kaitseväeteenistuskohustuslase või tegevväelase tervisenõuetele
							vastavuse hindamiseks</title>
					</xsl:when>
					<xsl:when test="urn:code/@code = '86'">
						<title>TSK teenistusülesannete täitmise ja tervisekahjustuse tekkimise
							vahelise meditsiinilise seose tuvastamiseks</title>
					</xsl:when>
					<xsl:when test="urn:code/@code = '87'">
						<title>TSK teenistusülesannete täitmise tõttu tekkinud tervisekahjustusest
							põhjustatud püsiva töövõimetuse tuvastamiseks</title>
					</xsl:when>
				</xsl:choose>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
				<script type="text/javascript">
					<xsl:text disable-output-escaping="yes"><![CDATA[
					/*! jQuery v3.2.1 | (c) JS Foundation and other contributors | jquery.org/license */
!function(a,b){"use strict";"object"==typeof module&&"object"==typeof module.exports?module.exports=a.document?b(a,!0):function(a){if(!a.document)throw new Error("jQuery requires a window with a document");return b(a)}:b(a)}("undefined"!=typeof window?window:this,function(a,b){"use strict";var c=[],d=a.document,e=Object.getPrototypeOf,f=c.slice,g=c.concat,h=c.push,i=c.indexOf,j={},k=j.toString,l=j.hasOwnProperty,m=l.toString,n=m.call(Object),o={};function p(a,b){b=b||d;var c=b.createElement("script");c.text=a,b.head.appendChild(c).parentNode.removeChild(c)}var q="3.2.1",r=function(a,b){return new r.fn.init(a,b)},s=/^[\s\uFEFF\xA0]+|[\s\uFEFF\xA0]+$/g,t=/^-ms-/,u=/-([a-z])/g,v=function(a,b){return b.toUpperCase()};r.fn=r.prototype={jquery:q,constructor:r,length:0,toArray:function(){return f.call(this)},get:function(a){return null==a?f.call(this):a<0?this[a+this.length]:this[a]},pushStack:function(a){var b=r.merge(this.constructor(),a);return b.prevObject=this,b},each:function(a){return r.each(this,a)},map:function(a){return this.pushStack(r.map(this,function(b,c){return a.call(b,c,b)}))},slice:function(){return this.pushStack(f.apply(this,arguments))},first:function(){return this.eq(0)},last:function(){return this.eq(-1)},eq:function(a){var b=this.length,c=+a+(a<0?b:0);return this.pushStack(c>=0&&c<b?[this[c]]:[])},end:function(){return this.prevObject||this.constructor()},push:h,sort:c.sort,splice:c.splice},r.extend=r.fn.extend=function(){var a,b,c,d,e,f,g=arguments[0]||{},h=1,i=arguments.length,j=!1;for("boolean"==typeof g&&(j=g,g=arguments[h]||{},h++),"object"==typeof g||r.isFunction(g)||(g={}),h===i&&(g=this,h--);h<i;h++)if(null!=(a=arguments[h]))for(b in a)c=g[b],d=a[b],g!==d&&(j&&d&&(r.isPlainObject(d)||(e=Array.isArray(d)))?(e?(e=!1,f=c&&Array.isArray(c)?c:[]):f=c&&r.isPlainObject(c)?c:{},g[b]=r.extend(j,f,d)):void 0!==d&&(g[b]=d));return g},r.extend({expando:"jQuery"+(q+Math.random()).replace(/\D/g,""),isReady:!0,error:function(a){throw new Error(a)},noop:function(){},isFunction:function(a){return"function"===r.type(a)},isWindow:function(a){return null!=a&&a===a.window},isNumeric:function(a){var b=r.type(a);return("number"===b||"string"===b)&&!isNaN(a-parseFloat(a))},isPlainObject:function(a){var b,c;return!(!a||"[object Object]"!==k.call(a))&&(!(b=e(a))||(c=l.call(b,"constructor")&&b.constructor,"function"==typeof c&&m.call(c)===n))},isEmptyObject:function(a){var b;for(b in a)return!1;return!0},type:function(a){return null==a?a+"":"object"==typeof a||"function"==typeof a?j[k.call(a)]||"object":typeof a},globalEval:function(a){p(a)},camelCase:function(a){return a.replace(t,"ms-").replace(u,v)},each:function(a,b){var c,d=0;if(w(a)){for(c=a.length;d<c;d++)if(b.call(a[d],d,a[d])===!1)break}else for(d in a)if(b.call(a[d],d,a[d])===!1)break;return a},trim:function(a){return null==a?"":(a+"").replace(s,"")},makeArray:function(a,b){var c=b||[];return null!=a&&(w(Object(a))?r.merge(c,"string"==typeof a?[a]:a):h.call(c,a)),c},inArray:function(a,b,c){return null==b?-1:i.call(b,a,c)},merge:function(a,b){for(var c=+b.length,d=0,e=a.length;d<c;d++)a[e++]=b[d];return a.length=e,a},grep:function(a,b,c){for(var d,e=[],f=0,g=a.length,h=!c;f<g;f++)d=!b(a[f],f),d!==h&&e.push(a[f]);return e},map:function(a,b,c){var d,e,f=0,h=[];if(w(a))for(d=a.length;f<d;f++)e=b(a[f],f,c),null!=e&&h.push(e);else for(f in a)e=b(a[f],f,c),null!=e&&h.push(e);return g.apply([],h)},guid:1,proxy:function(a,b){var c,d,e;if("string"==typeof b&&(c=a[b],b=a,a=c),r.isFunction(a))return d=f.call(arguments,2),e=function(){return a.apply(b||this,d.concat(f.call(arguments)))},e.guid=a.guid=a.guid||r.guid++,e},now:Date.now,support:o}),"function"==typeof Symbol&&(r.fn[Symbol.iterator]=c[Symbol.iterator]),r.each("Boolean Number String Function Array Date RegExp Object Error Symbol".split(" "),function(a,b){j["[object "+b+"]"]=b.toLowerCase()});function w(a){var b=!!a&&"length"in a&&a.length,c=r.type(a);return"function"!==c&&!r.isWindow(a)&&("array"===c||0===b||"number"==typeof b&&b>0&&b-1 in a)}var x=function(a){var b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u="sizzle"+1*new Date,v=a.document,w=0,x=0,y=ha(),z=ha(),A=ha(),B=function(a,b){return a===b&&(l=!0),0},C={}.hasOwnProperty,D=[],E=D.pop,F=D.push,G=D.push,H=D.slice,I=function(a,b){for(var c=0,d=a.length;c<d;c++)if(a[c]===b)return c;return-1},J="checked|selected|async|autofocus|autoplay|controls|defer|disabled|hidden|ismap|loop|multiple|open|readonly|required|scoped",K="[\\x20\\t\\r\\n\\f]",L="(?:\\\\.|[\\w-]|[^\0-\\xa0])+",M="\\["+K+"*("+L+")(?:"+K+"*([*^$|!~]?=)"+K+"*(?:'((?:\\\\.|[^\\\\'])*)'|\"((?:\\\\.|[^\\\\\"])*)\"|("+L+"))|)"+K+"*\\]",N=":("+L+")(?:\\((('((?:\\\\.|[^\\\\'])*)'|\"((?:\\\\.|[^\\\\\"])*)\")|((?:\\\\.|[^\\\\()[\\]]|"+M+")*)|.*)\\)|)",O=new RegExp(K+"+","g"),P=new RegExp("^"+K+"+|((?:^|[^\\\\])(?:\\\\.)*)"+K+"+$","g"),Q=new RegExp("^"+K+"*,"+K+"*"),R=new RegExp("^"+K+"*([>+~]|"+K+")"+K+"*"),S=new RegExp("="+K+"*([^\\]'\"]*?)"+K+"*\\]","g"),T=new RegExp(N),U=new RegExp("^"+L+"$"),V={ID:new RegExp("^#("+L+")"),CLASS:new RegExp("^\\.("+L+")"),TAG:new RegExp("^("+L+"|[*])"),ATTR:new RegExp("^"+M),PSEUDO:new RegExp("^"+N),CHILD:new RegExp("^:(only|first|last|nth|nth-last)-(child|of-type)(?:\\("+K+"*(even|odd|(([+-]|)(\\d*)n|)"+K+"*(?:([+-]|)"+K+"*(\\d+)|))"+K+"*\\)|)","i"),bool:new RegExp("^(?:"+J+")$","i"),needsContext:new RegExp("^"+K+"*[>+~]|:(even|odd|eq|gt|lt|nth|first|last)(?:\\("+K+"*((?:-\\d)?\\d*)"+K+"*\\)|)(?=[^-]|$)","i")},W=/^(?:input|select|textarea|button)$/i,X=/^h\d$/i,Y=/^[^{]+\{\s*\[native \w/,Z=/^(?:#([\w-]+)|(\w+)|\.([\w-]+))$/,$=/[+~]/,_=new RegExp("\\\\([\\da-f]{1,6}"+K+"?|("+K+")|.)","ig"),aa=function(a,b,c){var d="0x"+b-65536;return d!==d||c?b:d<0?String.fromCharCode(d+65536):String.fromCharCode(d>>10|55296,1023&d|56320)},ba=/([\0-\x1f\x7f]|^-?\d)|^-$|[^\0-\x1f\x7f-\uFFFF\w-]/g,ca=function(a,b){return b?"\0"===a?"\ufffd":a.slice(0,-1)+"\\"+a.charCodeAt(a.length-1).toString(16)+" ":"\\"+a},da=function(){m()},ea=ta(function(a){return a.disabled===!0&&("form"in a||"label"in a)},{dir:"parentNode",next:"legend"});try{G.apply(D=H.call(v.childNodes),v.childNodes),D[v.childNodes.length].nodeType}catch(fa){G={apply:D.length?function(a,b){F.apply(a,H.call(b))}:function(a,b){var c=a.length,d=0;while(a[c++]=b[d++]);a.length=c-1}}}function ga(a,b,d,e){var f,h,j,k,l,o,r,s=b&&b.ownerDocument,w=b?b.nodeType:9;if(d=d||[],"string"!=typeof a||!a||1!==w&&9!==w&&11!==w)return d;if(!e&&((b?b.ownerDocument||b:v)!==n&&m(b),b=b||n,p)){if(11!==w&&(l=Z.exec(a)))if(f=l[1]){if(9===w){if(!(j=b.getElementById(f)))return d;if(j.id===f)return d.push(j),d}else if(s&&(j=s.getElementById(f))&&t(b,j)&&j.id===f)return d.push(j),d}else{if(l[2])return G.apply(d,b.getElementsByTagName(a)),d;if((f=l[3])&&c.getElementsByClassName&&b.getElementsByClassName)return G.apply(d,b.getElementsByClassName(f)),d}if(c.qsa&&!A[a+" "]&&(!q||!q.test(a))){if(1!==w)s=b,r=a;else if("object"!==b.nodeName.toLowerCase()){(k=b.getAttribute("id"))?k=k.replace(ba,ca):b.setAttribute("id",k=u),o=g(a),h=o.length;while(h--)o[h]="#"+k+" "+sa(o[h]);r=o.join(","),s=$.test(a)&&qa(b.parentNode)||b}if(r)try{return G.apply(d,s.querySelectorAll(r)),d}catch(x){}finally{k===u&&b.removeAttribute("id")}}}return i(a.replace(P,"$1"),b,d,e)}function ha(){var a=[];function b(c,e){return a.push(c+" ")>d.cacheLength&&delete b[a.shift()],b[c+" "]=e}return b}function ia(a){return a[u]=!0,a}function ja(a){var b=n.createElement("fieldset");try{return!!a(b)}catch(c){return!1}finally{b.parentNode&&b.parentNode.removeChild(b),b=null}}function ka(a,b){var c=a.split("|"),e=c.length;while(e--)d.attrHandle[c[e]]=b}function la(a,b){var c=b&&a,d=c&&1===a.nodeType&&1===b.nodeType&&a.sourceIndex-b.sourceIndex;if(d)return d;if(c)while(c=c.nextSibling)if(c===b)return-1;return a?1:-1}function ma(a){return function(b){var c=b.nodeName.toLowerCase();return"input"===c&&b.type===a}}function na(a){return function(b){var c=b.nodeName.toLowerCase();return("input"===c||"button"===c)&&b.type===a}}function oa(a){return function(b){return"form"in b?b.parentNode&&b.disabled===!1?"label"in b?"label"in b.parentNode?b.parentNode.disabled===a:b.disabled===a:b.isDisabled===a||b.isDisabled!==!a&&ea(b)===a:b.disabled===a:"label"in b&&b.disabled===a}}function pa(a){return ia(function(b){return b=+b,ia(function(c,d){var e,f=a([],c.length,b),g=f.length;while(g--)c[e=f[g]]&&(c[e]=!(d[e]=c[e]))})})}function qa(a){return a&&"undefined"!=typeof a.getElementsByTagName&&a}c=ga.support={},f=ga.isXML=function(a){var b=a&&(a.ownerDocument||a).documentElement;return!!b&&"HTML"!==b.nodeName},m=ga.setDocument=function(a){var b,e,g=a?a.ownerDocument||a:v;return g!==n&&9===g.nodeType&&g.documentElement?(n=g,o=n.documentElement,p=!f(n),v!==n&&(e=n.defaultView)&&e.top!==e&&(e.addEventListener?e.addEventListener("unload",da,!1):e.attachEvent&&e.attachEvent("onunload",da)),c.attributes=ja(function(a){return a.className="i",!a.getAttribute("className")}),c.getElementsByTagName=ja(function(a){return a.appendChild(n.createComment("")),!a.getElementsByTagName("*").length}),c.getElementsByClassName=Y.test(n.getElementsByClassName),c.getById=ja(function(a){return o.appendChild(a).id=u,!n.getElementsByName||!n.getElementsByName(u).length}),c.getById?(d.filter.ID=function(a){var b=a.replace(_,aa);return function(a){return a.getAttribute("id")===b}},d.find.ID=function(a,b){if("undefined"!=typeof b.getElementById&&p){var c=b.getElementById(a);return c?[c]:[]}}):(d.filter.ID=function(a){var b=a.replace(_,aa);return function(a){var c="undefined"!=typeof a.getAttributeNode&&a.getAttributeNode("id");return c&&c.value===b}},d.find.ID=function(a,b){if("undefined"!=typeof b.getElementById&&p){var c,d,e,f=b.getElementById(a);if(f){if(c=f.getAttributeNode("id"),c&&c.value===a)return[f];e=b.getElementsByName(a),d=0;while(f=e[d++])if(c=f.getAttributeNode("id"),c&&c.value===a)return[f]}return[]}}),d.find.TAG=c.getElementsByTagName?function(a,b){return"undefined"!=typeof b.getElementsByTagName?b.getElementsByTagName(a):c.qsa?b.querySelectorAll(a):void 0}:function(a,b){var c,d=[],e=0,f=b.getElementsByTagName(a);if("*"===a){while(c=f[e++])1===c.nodeType&&d.push(c);return d}return f},d.find.CLASS=c.getElementsByClassName&&function(a,b){if("undefined"!=typeof b.getElementsByClassName&&p)return b.getElementsByClassName(a)},r=[],q=[],(c.qsa=Y.test(n.querySelectorAll))&&(ja(function(a){o.appendChild(a).innerHTML="<a id='"+u+"'></a><select id='"+u+"-\r\\' msallowcapture=''><option selected=''></option></select>",a.querySelectorAll("[msallowcapture^='']").length&&q.push("[*^$]="+K+"*(?:''|\"\")"),a.querySelectorAll("[selected]").length||q.push("\\["+K+"*(?:value|"+J+")"),a.querySelectorAll("[id~="+u+"-]").length||q.push("~="),a.querySelectorAll(":checked").length||q.push(":checked"),a.querySelectorAll("a#"+u+"+*").length||q.push(".#.+[+~]")}),ja(function(a){a.innerHTML="<a href='' disabled='disabled'></a><select disabled='disabled'><option/></select>";var b=n.createElement("input");b.setAttribute("type","hidden"),a.appendChild(b).setAttribute("name","D"),a.querySelectorAll("[name=d]").length&&q.push("name"+K+"*[*^$|!~]?="),2!==a.querySelectorAll(":enabled").length&&q.push(":enabled",":disabled"),o.appendChild(a).disabled=!0,2!==a.querySelectorAll(":disabled").length&&q.push(":enabled",":disabled"),a.querySelectorAll("*,:x"),q.push(",.*:")})),(c.matchesSelector=Y.test(s=o.matches||o.webkitMatchesSelector||o.mozMatchesSelector||o.oMatchesSelector||o.msMatchesSelector))&&ja(function(a){c.disconnectedMatch=s.call(a,"*"),s.call(a,"[s!='']:x"),r.push("!=",N)}),q=q.length&&new RegExp(q.join("|")),r=r.length&&new RegExp(r.join("|")),b=Y.test(o.compareDocumentPosition),t=b||Y.test(o.contains)?function(a,b){var c=9===a.nodeType?a.documentElement:a,d=b&&b.parentNode;return a===d||!(!d||1!==d.nodeType||!(c.contains?c.contains(d):a.compareDocumentPosition&&16&a.compareDocumentPosition(d)))}:function(a,b){if(b)while(b=b.parentNode)if(b===a)return!0;return!1},B=b?function(a,b){if(a===b)return l=!0,0;var d=!a.compareDocumentPosition-!b.compareDocumentPosition;return d?d:(d=(a.ownerDocument||a)===(b.ownerDocument||b)?a.compareDocumentPosition(b):1,1&d||!c.sortDetached&&b.compareDocumentPosition(a)===d?a===n||a.ownerDocument===v&&t(v,a)?-1:b===n||b.ownerDocument===v&&t(v,b)?1:k?I(k,a)-I(k,b):0:4&d?-1:1)}:function(a,b){if(a===b)return l=!0,0;var c,d=0,e=a.parentNode,f=b.parentNode,g=[a],h=[b];if(!e||!f)return a===n?-1:b===n?1:e?-1:f?1:k?I(k,a)-I(k,b):0;if(e===f)return la(a,b);c=a;while(c=c.parentNode)g.unshift(c);c=b;while(c=c.parentNode)h.unshift(c);while(g[d]===h[d])d++;return d?la(g[d],h[d]):g[d]===v?-1:h[d]===v?1:0},n):n},ga.matches=function(a,b){return ga(a,null,null,b)},ga.matchesSelector=function(a,b){if((a.ownerDocument||a)!==n&&m(a),b=b.replace(S,"='$1']"),c.matchesSelector&&p&&!A[b+" "]&&(!r||!r.test(b))&&(!q||!q.test(b)))try{var d=s.call(a,b);if(d||c.disconnectedMatch||a.document&&11!==a.document.nodeType)return d}catch(e){}return ga(b,n,null,[a]).length>0},ga.contains=function(a,b){return(a.ownerDocument||a)!==n&&m(a),t(a,b)},ga.attr=function(a,b){(a.ownerDocument||a)!==n&&m(a);var e=d.attrHandle[b.toLowerCase()],f=e&&C.call(d.attrHandle,b.toLowerCase())?e(a,b,!p):void 0;return void 0!==f?f:c.attributes||!p?a.getAttribute(b):(f=a.getAttributeNode(b))&&f.specified?f.value:null},ga.escape=function(a){return(a+"").replace(ba,ca)},ga.error=function(a){throw new Error("Syntax error, unrecognized expression: "+a)},ga.uniqueSort=function(a){var b,d=[],e=0,f=0;if(l=!c.detectDuplicates,k=!c.sortStable&&a.slice(0),a.sort(B),l){while(b=a[f++])b===a[f]&&(e=d.push(f));while(e--)a.splice(d[e],1)}return k=null,a},e=ga.getText=function(a){var b,c="",d=0,f=a.nodeType;if(f){if(1===f||9===f||11===f){if("string"==typeof a.textContent)return a.textContent;for(a=a.firstChild;a;a=a.nextSibling)c+=e(a)}else if(3===f||4===f)return a.nodeValue}else while(b=a[d++])c+=e(b);return c},d=ga.selectors={cacheLength:50,createPseudo:ia,match:V,attrHandle:{},find:{},relative:{">":{dir:"parentNode",first:!0}," ":{dir:"parentNode"},"+":{dir:"previousSibling",first:!0},"~":{dir:"previousSibling"}},preFilter:{ATTR:function(a){return a[1]=a[1].replace(_,aa),a[3]=(a[3]||a[4]||a[5]||"").replace(_,aa),"~="===a[2]&&(a[3]=" "+a[3]+" "),a.slice(0,4)},CHILD:function(a){return a[1]=a[1].toLowerCase(),"nth"===a[1].slice(0,3)?(a[3]||ga.error(a[0]),a[4]=+(a[4]?a[5]+(a[6]||1):2*("even"===a[3]||"odd"===a[3])),a[5]=+(a[7]+a[8]||"odd"===a[3])):a[3]&&ga.error(a[0]),a},PSEUDO:function(a){var b,c=!a[6]&&a[2];return V.CHILD.test(a[0])?null:(a[3]?a[2]=a[4]||a[5]||"":c&&T.test(c)&&(b=g(c,!0))&&(b=c.indexOf(")",c.length-b)-c.length)&&(a[0]=a[0].slice(0,b),a[2]=c.slice(0,b)),a.slice(0,3))}},filter:{TAG:function(a){var b=a.replace(_,aa).toLowerCase();return"*"===a?function(){return!0}:function(a){return a.nodeName&&a.nodeName.toLowerCase()===b}},CLASS:function(a){var b=y[a+" "];return b||(b=new RegExp("(^|"+K+")"+a+"("+K+"|$)"))&&y(a,function(a){return b.test("string"==typeof a.className&&a.className||"undefined"!=typeof a.getAttribute&&a.getAttribute("class")||"")})},ATTR:function(a,b,c){return function(d){var e=ga.attr(d,a);return null==e?"!="===b:!b||(e+="","="===b?e===c:"!="===b?e!==c:"^="===b?c&&0===e.indexOf(c):"*="===b?c&&e.indexOf(c)>-1:"$="===b?c&&e.slice(-c.length)===c:"~="===b?(" "+e.replace(O," ")+" ").indexOf(c)>-1:"|="===b&&(e===c||e.slice(0,c.length+1)===c+"-"))}},CHILD:function(a,b,c,d,e){var f="nth"!==a.slice(0,3),g="last"!==a.slice(-4),h="of-type"===b;return 1===d&&0===e?function(a){return!!a.parentNode}:function(b,c,i){var j,k,l,m,n,o,p=f!==g?"nextSibling":"previousSibling",q=b.parentNode,r=h&&b.nodeName.toLowerCase(),s=!i&&!h,t=!1;if(q){if(f){while(p){m=b;while(m=m[p])if(h?m.nodeName.toLowerCase()===r:1===m.nodeType)return!1;o=p="only"===a&&!o&&"nextSibling"}return!0}if(o=[g?q.firstChild:q.lastChild],g&&s){m=q,l=m[u]||(m[u]={}),k=l[m.uniqueID]||(l[m.uniqueID]={}),j=k[a]||[],n=j[0]===w&&j[1],t=n&&j[2],m=n&&q.childNodes[n];while(m=++n&&m&&m[p]||(t=n=0)||o.pop())if(1===m.nodeType&&++t&&m===b){k[a]=[w,n,t];break}}else if(s&&(m=b,l=m[u]||(m[u]={}),k=l[m.uniqueID]||(l[m.uniqueID]={}),j=k[a]||[],n=j[0]===w&&j[1],t=n),t===!1)while(m=++n&&m&&m[p]||(t=n=0)||o.pop())if((h?m.nodeName.toLowerCase()===r:1===m.nodeType)&&++t&&(s&&(l=m[u]||(m[u]={}),k=l[m.uniqueID]||(l[m.uniqueID]={}),k[a]=[w,t]),m===b))break;return t-=e,t===d||t%d===0&&t/d>=0}}},PSEUDO:function(a,b){var c,e=d.pseudos[a]||d.setFilters[a.toLowerCase()]||ga.error("unsupported pseudo: "+a);return e[u]?e(b):e.length>1?(c=[a,a,"",b],d.setFilters.hasOwnProperty(a.toLowerCase())?ia(function(a,c){var d,f=e(a,b),g=f.length;while(g--)d=I(a,f[g]),a[d]=!(c[d]=f[g])}):function(a){return e(a,0,c)}):e}},pseudos:{not:ia(function(a){var b=[],c=[],d=h(a.replace(P,"$1"));return d[u]?ia(function(a,b,c,e){var f,g=d(a,null,e,[]),h=a.length;while(h--)(f=g[h])&&(a[h]=!(b[h]=f))}):function(a,e,f){return b[0]=a,d(b,null,f,c),b[0]=null,!c.pop()}}),has:ia(function(a){return function(b){return ga(a,b).length>0}}),contains:ia(function(a){return a=a.replace(_,aa),function(b){return(b.textContent||b.innerText||e(b)).indexOf(a)>-1}}),lang:ia(function(a){return U.test(a||"")||ga.error("unsupported lang: "+a),a=a.replace(_,aa).toLowerCase(),function(b){var c;do if(c=p?b.lang:b.getAttribute("xml:lang")||b.getAttribute("lang"))return c=c.toLowerCase(),c===a||0===c.indexOf(a+"-");while((b=b.parentNode)&&1===b.nodeType);return!1}}),target:function(b){var c=a.location&&a.location.hash;return c&&c.slice(1)===b.id},root:function(a){return a===o},focus:function(a){return a===n.activeElement&&(!n.hasFocus||n.hasFocus())&&!!(a.type||a.href||~a.tabIndex)},enabled:oa(!1),disabled:oa(!0),checked:function(a){var b=a.nodeName.toLowerCase();return"input"===b&&!!a.checked||"option"===b&&!!a.selected},selected:function(a){return a.parentNode&&a.parentNode.selectedIndex,a.selected===!0},empty:function(a){for(a=a.firstChild;a;a=a.nextSibling)if(a.nodeType<6)return!1;return!0},parent:function(a){return!d.pseudos.empty(a)},header:function(a){return X.test(a.nodeName)},input:function(a){return W.test(a.nodeName)},button:function(a){var b=a.nodeName.toLowerCase();return"input"===b&&"button"===a.type||"button"===b},text:function(a){var b;return"input"===a.nodeName.toLowerCase()&&"text"===a.type&&(null==(b=a.getAttribute("type"))||"text"===b.toLowerCase())},first:pa(function(){return[0]}),last:pa(function(a,b){return[b-1]}),eq:pa(function(a,b,c){return[c<0?c+b:c]}),even:pa(function(a,b){for(var c=0;c<b;c+=2)a.push(c);return a}),odd:pa(function(a,b){for(var c=1;c<b;c+=2)a.push(c);return a}),lt:pa(function(a,b,c){for(var d=c<0?c+b:c;--d>=0;)a.push(d);return a}),gt:pa(function(a,b,c){for(var d=c<0?c+b:c;++d<b;)a.push(d);return a})}},d.pseudos.nth=d.pseudos.eq;for(b in{radio:!0,checkbox:!0,file:!0,password:!0,image:!0})d.pseudos[b]=ma(b);for(b in{submit:!0,reset:!0})d.pseudos[b]=na(b);function ra(){}ra.prototype=d.filters=d.pseudos,d.setFilters=new ra,g=ga.tokenize=function(a,b){var c,e,f,g,h,i,j,k=z[a+" "];if(k)return b?0:k.slice(0);h=a,i=[],j=d.preFilter;while(h){c&&!(e=Q.exec(h))||(e&&(h=h.slice(e[0].length)||h),i.push(f=[])),c=!1,(e=R.exec(h))&&(c=e.shift(),f.push({value:c,type:e[0].replace(P," ")}),h=h.slice(c.length));for(g in d.filter)!(e=V[g].exec(h))||j[g]&&!(e=j[g](e))||(c=e.shift(),f.push({value:c,type:g,matches:e}),h=h.slice(c.length));if(!c)break}return b?h.length:h?ga.error(a):z(a,i).slice(0)};function sa(a){for(var b=0,c=a.length,d="";b<c;b++)d+=a[b].value;return d}function ta(a,b,c){var d=b.dir,e=b.next,f=e||d,g=c&&"parentNode"===f,h=x++;return b.first?function(b,c,e){while(b=b[d])if(1===b.nodeType||g)return a(b,c,e);return!1}:function(b,c,i){var j,k,l,m=[w,h];if(i){while(b=b[d])if((1===b.nodeType||g)&&a(b,c,i))return!0}else while(b=b[d])if(1===b.nodeType||g)if(l=b[u]||(b[u]={}),k=l[b.uniqueID]||(l[b.uniqueID]={}),e&&e===b.nodeName.toLowerCase())b=b[d]||b;else{if((j=k[f])&&j[0]===w&&j[1]===h)return m[2]=j[2];if(k[f]=m,m[2]=a(b,c,i))return!0}return!1}}function ua(a){return a.length>1?function(b,c,d){var e=a.length;while(e--)if(!a[e](b,c,d))return!1;return!0}:a[0]}function va(a,b,c){for(var d=0,e=b.length;d<e;d++)ga(a,b[d],c);return c}function wa(a,b,c,d,e){for(var f,g=[],h=0,i=a.length,j=null!=b;h<i;h++)(f=a[h])&&(c&&!c(f,d,e)||(g.push(f),j&&b.push(h)));return g}function xa(a,b,c,d,e,f){return d&&!d[u]&&(d=xa(d)),e&&!e[u]&&(e=xa(e,f)),ia(function(f,g,h,i){var j,k,l,m=[],n=[],o=g.length,p=f||va(b||"*",h.nodeType?[h]:h,[]),q=!a||!f&&b?p:wa(p,m,a,h,i),r=c?e||(f?a:o||d)?[]:g:q;if(c&&c(q,r,h,i),d){j=wa(r,n),d(j,[],h,i),k=j.length;while(k--)(l=j[k])&&(r[n[k]]=!(q[n[k]]=l))}if(f){if(e||a){if(e){j=[],k=r.length;while(k--)(l=r[k])&&j.push(q[k]=l);e(null,r=[],j,i)}k=r.length;while(k--)(l=r[k])&&(j=e?I(f,l):m[k])>-1&&(f[j]=!(g[j]=l))}}else r=wa(r===g?r.splice(o,r.length):r),e?e(null,g,r,i):G.apply(g,r)})}function ya(a){for(var b,c,e,f=a.length,g=d.relative[a[0].type],h=g||d.relative[" "],i=g?1:0,k=ta(function(a){return a===b},h,!0),l=ta(function(a){return I(b,a)>-1},h,!0),m=[function(a,c,d){var e=!g&&(d||c!==j)||((b=c).nodeType?k(a,c,d):l(a,c,d));return b=null,e}];i<f;i++)if(c=d.relative[a[i].type])m=[ta(ua(m),c)];else{if(c=d.filter[a[i].type].apply(null,a[i].matches),c[u]){for(e=++i;e<f;e++)if(d.relative[a[e].type])break;return xa(i>1&&ua(m),i>1&&sa(a.slice(0,i-1).concat({value:" "===a[i-2].type?"*":""})).replace(P,"$1"),c,i<e&&ya(a.slice(i,e)),e<f&&ya(a=a.slice(e)),e<f&&sa(a))}m.push(c)}return ua(m)}function za(a,b){var c=b.length>0,e=a.length>0,f=function(f,g,h,i,k){var l,o,q,r=0,s="0",t=f&&[],u=[],v=j,x=f||e&&d.find.TAG("*",k),y=w+=null==v?1:Math.random()||.1,z=x.length;for(k&&(j=g===n||g||k);s!==z&&null!=(l=x[s]);s++){if(e&&l){o=0,g||l.ownerDocument===n||(m(l),h=!p);while(q=a[o++])if(q(l,g||n,h)){i.push(l);break}k&&(w=y)}c&&((l=!q&&l)&&r--,f&&t.push(l))}if(r+=s,c&&s!==r){o=0;while(q=b[o++])q(t,u,g,h);if(f){if(r>0)while(s--)t[s]||u[s]||(u[s]=E.call(i));u=wa(u)}G.apply(i,u),k&&!f&&u.length>0&&r+b.length>1&&ga.uniqueSort(i)}return k&&(w=y,j=v),t};return c?ia(f):f}return h=ga.compile=function(a,b){var c,d=[],e=[],f=A[a+" "];if(!f){b||(b=g(a)),c=b.length;while(c--)f=ya(b[c]),f[u]?d.push(f):e.push(f);f=A(a,za(e,d)),f.selector=a}return f},i=ga.select=function(a,b,c,e){var f,i,j,k,l,m="function"==typeof a&&a,n=!e&&g(a=m.selector||a);if(c=c||[],1===n.length){if(i=n[0]=n[0].slice(0),i.length>2&&"ID"===(j=i[0]).type&&9===b.nodeType&&p&&d.relative[i[1].type]){if(b=(d.find.ID(j.matches[0].replace(_,aa),b)||[])[0],!b)return c;m&&(b=b.parentNode),a=a.slice(i.shift().value.length)}f=V.needsContext.test(a)?0:i.length;while(f--){if(j=i[f],d.relative[k=j.type])break;if((l=d.find[k])&&(e=l(j.matches[0].replace(_,aa),$.test(i[0].type)&&qa(b.parentNode)||b))){if(i.splice(f,1),a=e.length&&sa(i),!a)return G.apply(c,e),c;break}}}return(m||h(a,n))(e,b,!p,c,!b||$.test(a)&&qa(b.parentNode)||b),c},c.sortStable=u.split("").sort(B).join("")===u,c.detectDuplicates=!!l,m(),c.sortDetached=ja(function(a){return 1&a.compareDocumentPosition(n.createElement("fieldset"))}),ja(function(a){return a.innerHTML="<a href='#'></a>","#"===a.firstChild.getAttribute("href")})||ka("type|href|height|width",function(a,b,c){if(!c)return a.getAttribute(b,"type"===b.toLowerCase()?1:2)}),c.attributes&&ja(function(a){return a.innerHTML="<input/>",a.firstChild.setAttribute("value",""),""===a.firstChild.getAttribute("value")})||ka("value",function(a,b,c){if(!c&&"input"===a.nodeName.toLowerCase())return a.defaultValue}),ja(function(a){return null==a.getAttribute("disabled")})||ka(J,function(a,b,c){var d;if(!c)return a[b]===!0?b.toLowerCase():(d=a.getAttributeNode(b))&&d.specified?d.value:null}),ga}(a);r.find=x,r.expr=x.selectors,r.expr[":"]=r.expr.pseudos,r.uniqueSort=r.unique=x.uniqueSort,r.text=x.getText,r.isXMLDoc=x.isXML,r.contains=x.contains,r.escapeSelector=x.escape;var y=function(a,b,c){var d=[],e=void 0!==c;while((a=a[b])&&9!==a.nodeType)if(1===a.nodeType){if(e&&r(a).is(c))break;d.push(a)}return d},z=function(a,b){for(var c=[];a;a=a.nextSibling)1===a.nodeType&&a!==b&&c.push(a);return c},A=r.expr.match.needsContext;function B(a,b){return a.nodeName&&a.nodeName.toLowerCase()===b.toLowerCase()}var C=/^<([a-z][^\/\0>:\x20\t\r\n\f]*)[\x20\t\r\n\f]*\/?>(?:<\/\1>|)$/i,D=/^.[^:#\[\.,]*$/;function E(a,b,c){return r.isFunction(b)?r.grep(a,function(a,d){return!!b.call(a,d,a)!==c}):b.nodeType?r.grep(a,function(a){return a===b!==c}):"string"!=typeof b?r.grep(a,function(a){return i.call(b,a)>-1!==c}):D.test(b)?r.filter(b,a,c):(b=r.filter(b,a),r.grep(a,function(a){return i.call(b,a)>-1!==c&&1===a.nodeType}))}r.filter=function(a,b,c){var d=b[0];return c&&(a=":not("+a+")"),1===b.length&&1===d.nodeType?r.find.matchesSelector(d,a)?[d]:[]:r.find.matches(a,r.grep(b,function(a){return 1===a.nodeType}))},r.fn.extend({find:function(a){var b,c,d=this.length,e=this;if("string"!=typeof a)return this.pushStack(r(a).filter(function(){for(b=0;b<d;b++)if(r.contains(e[b],this))return!0}));for(c=this.pushStack([]),b=0;b<d;b++)r.find(a,e[b],c);return d>1?r.uniqueSort(c):c},filter:function(a){return this.pushStack(E(this,a||[],!1))},not:function(a){return this.pushStack(E(this,a||[],!0))},is:function(a){return!!E(this,"string"==typeof a&&A.test(a)?r(a):a||[],!1).length}});var F,G=/^(?:\s*(<[\w\W]+>)[^>]*|#([\w-]+))$/,H=r.fn.init=function(a,b,c){var e,f;if(!a)return this;if(c=c||F,"string"==typeof a){if(e="<"===a[0]&&">"===a[a.length-1]&&a.length>=3?[null,a,null]:G.exec(a),!e||!e[1]&&b)return!b||b.jquery?(b||c).find(a):this.constructor(b).find(a);if(e[1]){if(b=b instanceof r?b[0]:b,r.merge(this,r.parseHTML(e[1],b&&b.nodeType?b.ownerDocument||b:d,!0)),C.test(e[1])&&r.isPlainObject(b))for(e in b)r.isFunction(this[e])?this[e](b[e]):this.attr(e,b[e]);return this}return f=d.getElementById(e[2]),f&&(this[0]=f,this.length=1),this}return a.nodeType?(this[0]=a,this.length=1,this):r.isFunction(a)?void 0!==c.ready?c.ready(a):a(r):r.makeArray(a,this)};H.prototype=r.fn,F=r(d);var I=/^(?:parents|prev(?:Until|All))/,J={children:!0,contents:!0,next:!0,prev:!0};r.fn.extend({has:function(a){var b=r(a,this),c=b.length;return this.filter(function(){for(var a=0;a<c;a++)if(r.contains(this,b[a]))return!0})},closest:function(a,b){var c,d=0,e=this.length,f=[],g="string"!=typeof a&&r(a);if(!A.test(a))for(;d<e;d++)for(c=this[d];c&&c!==b;c=c.parentNode)if(c.nodeType<11&&(g?g.index(c)>-1:1===c.nodeType&&r.find.matchesSelector(c,a))){f.push(c);break}return this.pushStack(f.length>1?r.uniqueSort(f):f)},index:function(a){return a?"string"==typeof a?i.call(r(a),this[0]):i.call(this,a.jquery?a[0]:a):this[0]&&this[0].parentNode?this.first().prevAll().length:-1},add:function(a,b){return this.pushStack(r.uniqueSort(r.merge(this.get(),r(a,b))))},addBack:function(a){return this.add(null==a?this.prevObject:this.prevObject.filter(a))}});function K(a,b){while((a=a[b])&&1!==a.nodeType);return a}r.each({parent:function(a){var b=a.parentNode;return b&&11!==b.nodeType?b:null},parents:function(a){return y(a,"parentNode")},parentsUntil:function(a,b,c){return y(a,"parentNode",c)},next:function(a){return K(a,"nextSibling")},prev:function(a){return K(a,"previousSibling")},nextAll:function(a){return y(a,"nextSibling")},prevAll:function(a){return y(a,"previousSibling")},nextUntil:function(a,b,c){return y(a,"nextSibling",c)},prevUntil:function(a,b,c){return y(a,"previousSibling",c)},siblings:function(a){return z((a.parentNode||{}).firstChild,a)},children:function(a){return z(a.firstChild)},contents:function(a){return B(a,"iframe")?a.contentDocument:(B(a,"template")&&(a=a.content||a),r.merge([],a.childNodes))}},function(a,b){r.fn[a]=function(c,d){var e=r.map(this,b,c);return"Until"!==a.slice(-5)&&(d=c),d&&"string"==typeof d&&(e=r.filter(d,e)),this.length>1&&(J[a]||r.uniqueSort(e),I.test(a)&&e.reverse()),this.pushStack(e)}});var L=/[^\x20\t\r\n\f]+/g;function M(a){var b={};return r.each(a.match(L)||[],function(a,c){b[c]=!0}),b}r.Callbacks=function(a){a="string"==typeof a?M(a):r.extend({},a);var b,c,d,e,f=[],g=[],h=-1,i=function(){for(e=e||a.once,d=b=!0;g.length;h=-1){c=g.shift();while(++h<f.length)f[h].apply(c[0],c[1])===!1&&a.stopOnFalse&&(h=f.length,c=!1)}a.memory||(c=!1),b=!1,e&&(f=c?[]:"")},j={add:function(){return f&&(c&&!b&&(h=f.length-1,g.push(c)),function d(b){r.each(b,function(b,c){r.isFunction(c)?a.unique&&j.has(c)||f.push(c):c&&c.length&&"string"!==r.type(c)&&d(c)})}(arguments),c&&!b&&i()),this},remove:function(){return r.each(arguments,function(a,b){var c;while((c=r.inArray(b,f,c))>-1)f.splice(c,1),c<=h&&h--}),this},has:function(a){return a?r.inArray(a,f)>-1:f.length>0},empty:function(){return f&&(f=[]),this},disable:function(){return e=g=[],f=c="",this},disabled:function(){return!f},lock:function(){return e=g=[],c||b||(f=c=""),this},locked:function(){return!!e},fireWith:function(a,c){return e||(c=c||[],c=[a,c.slice?c.slice():c],g.push(c),b||i()),this},fire:function(){return j.fireWith(this,arguments),this},fired:function(){return!!d}};return j};function N(a){return a}function O(a){throw a}function P(a,b,c,d){var e;try{a&&r.isFunction(e=a.promise)?e.call(a).done(b).fail(c):a&&r.isFunction(e=a.then)?e.call(a,b,c):b.apply(void 0,[a].slice(d))}catch(a){c.apply(void 0,[a])}}r.extend({Deferred:function(b){var c=[["notify","progress",r.Callbacks("memory"),r.Callbacks("memory"),2],["resolve","done",r.Callbacks("once memory"),r.Callbacks("once memory"),0,"resolved"],["reject","fail",r.Callbacks("once memory"),r.Callbacks("once memory"),1,"rejected"]],d="pending",e={state:function(){return d},always:function(){return f.done(arguments).fail(arguments),this},"catch":function(a){return e.then(null,a)},pipe:function(){var a=arguments;return r.Deferred(function(b){r.each(c,function(c,d){var e=r.isFunction(a[d[4]])&&a[d[4]];f[d[1]](function(){var a=e&&e.apply(this,arguments);a&&r.isFunction(a.promise)?a.promise().progress(b.notify).done(b.resolve).fail(b.reject):b[d[0]+"With"](this,e?[a]:arguments)})}),a=null}).promise()},then:function(b,d,e){var f=0;function g(b,c,d,e){return function(){var h=this,i=arguments,j=function(){var a,j;if(!(b<f)){if(a=d.apply(h,i),a===c.promise())throw new TypeError("Thenable self-resolution");j=a&&("object"==typeof a||"function"==typeof a)&&a.then,r.isFunction(j)?e?j.call(a,g(f,c,N,e),g(f,c,O,e)):(f++,j.call(a,g(f,c,N,e),g(f,c,O,e),g(f,c,N,c.notifyWith))):(d!==N&&(h=void 0,i=[a]),(e||c.resolveWith)(h,i))}},k=e?j:function(){try{j()}catch(a){r.Deferred.exceptionHook&&r.Deferred.exceptionHook(a,k.stackTrace),b+1>=f&&(d!==O&&(h=void 0,i=[a]),c.rejectWith(h,i))}};b?k():(r.Deferred.getStackHook&&(k.stackTrace=r.Deferred.getStackHook()),a.setTimeout(k))}}return r.Deferred(function(a){c[0][3].add(g(0,a,r.isFunction(e)?e:N,a.notifyWith)),c[1][3].add(g(0,a,r.isFunction(b)?b:N)),c[2][3].add(g(0,a,r.isFunction(d)?d:O))}).promise()},promise:function(a){return null!=a?r.extend(a,e):e}},f={};return r.each(c,function(a,b){var g=b[2],h=b[5];e[b[1]]=g.add,h&&g.add(function(){d=h},c[3-a][2].disable,c[0][2].lock),g.add(b[3].fire),f[b[0]]=function(){return f[b[0]+"With"](this===f?void 0:this,arguments),this},f[b[0]+"With"]=g.fireWith}),e.promise(f),b&&b.call(f,f),f},when:function(a){var b=arguments.length,c=b,d=Array(c),e=f.call(arguments),g=r.Deferred(),h=function(a){return function(c){d[a]=this,e[a]=arguments.length>1?f.call(arguments):c,--b||g.resolveWith(d,e)}};if(b<=1&&(P(a,g.done(h(c)).resolve,g.reject,!b),"pending"===g.state()||r.isFunction(e[c]&&e[c].then)))return g.then();while(c--)P(e[c],h(c),g.reject);return g.promise()}});var Q=/^(Eval|Internal|Range|Reference|Syntax|Type|URI)Error$/;r.Deferred.exceptionHook=function(b,c){a.console&&a.console.warn&&b&&Q.test(b.name)&&a.console.warn("jQuery.Deferred exception: "+b.message,b.stack,c)},r.readyException=function(b){a.setTimeout(function(){throw b})};var R=r.Deferred();r.fn.ready=function(a){return R.then(a)["catch"](function(a){r.readyException(a)}),this},r.extend({isReady:!1,readyWait:1,ready:function(a){(a===!0?--r.readyWait:r.isReady)||(r.isReady=!0,a!==!0&&--r.readyWait>0||R.resolveWith(d,[r]))}}),r.ready.then=R.then;function S(){d.removeEventListener("DOMContentLoaded",S),
a.removeEventListener("load",S),r.ready()}"complete"===d.readyState||"loading"!==d.readyState&&!d.documentElement.doScroll?a.setTimeout(r.ready):(d.addEventListener("DOMContentLoaded",S),a.addEventListener("load",S));var T=function(a,b,c,d,e,f,g){var h=0,i=a.length,j=null==c;if("object"===r.type(c)){e=!0;for(h in c)T(a,b,h,c[h],!0,f,g)}else if(void 0!==d&&(e=!0,r.isFunction(d)||(g=!0),j&&(g?(b.call(a,d),b=null):(j=b,b=function(a,b,c){return j.call(r(a),c)})),b))for(;h<i;h++)b(a[h],c,g?d:d.call(a[h],h,b(a[h],c)));return e?a:j?b.call(a):i?b(a[0],c):f},U=function(a){return 1===a.nodeType||9===a.nodeType||!+a.nodeType};function V(){this.expando=r.expando+V.uid++}V.uid=1,V.prototype={cache:function(a){var b=a[this.expando];return b||(b={},U(a)&&(a.nodeType?a[this.expando]=b:Object.defineProperty(a,this.expando,{value:b,configurable:!0}))),b},set:function(a,b,c){var d,e=this.cache(a);if("string"==typeof b)e[r.camelCase(b)]=c;else for(d in b)e[r.camelCase(d)]=b[d];return e},get:function(a,b){return void 0===b?this.cache(a):a[this.expando]&&a[this.expando][r.camelCase(b)]},access:function(a,b,c){return void 0===b||b&&"string"==typeof b&&void 0===c?this.get(a,b):(this.set(a,b,c),void 0!==c?c:b)},remove:function(a,b){var c,d=a[this.expando];if(void 0!==d){if(void 0!==b){Array.isArray(b)?b=b.map(r.camelCase):(b=r.camelCase(b),b=b in d?[b]:b.match(L)||[]),c=b.length;while(c--)delete d[b[c]]}(void 0===b||r.isEmptyObject(d))&&(a.nodeType?a[this.expando]=void 0:delete a[this.expando])}},hasData:function(a){var b=a[this.expando];return void 0!==b&&!r.isEmptyObject(b)}};var W=new V,X=new V,Y=/^(?:\{[\w\W]*\}|\[[\w\W]*\])$/,Z=/[A-Z]/g;function $(a){return"true"===a||"false"!==a&&("null"===a?null:a===+a+""?+a:Y.test(a)?JSON.parse(a):a)}function _(a,b,c){var d;if(void 0===c&&1===a.nodeType)if(d="data-"+b.replace(Z,"-$&").toLowerCase(),c=a.getAttribute(d),"string"==typeof c){try{c=$(c)}catch(e){}X.set(a,b,c)}else c=void 0;return c}r.extend({hasData:function(a){return X.hasData(a)||W.hasData(a)},data:function(a,b,c){return X.access(a,b,c)},removeData:function(a,b){X.remove(a,b)},_data:function(a,b,c){return W.access(a,b,c)},_removeData:function(a,b){W.remove(a,b)}}),r.fn.extend({data:function(a,b){var c,d,e,f=this[0],g=f&&f.attributes;if(void 0===a){if(this.length&&(e=X.get(f),1===f.nodeType&&!W.get(f,"hasDataAttrs"))){c=g.length;while(c--)g[c]&&(d=g[c].name,0===d.indexOf("data-")&&(d=r.camelCase(d.slice(5)),_(f,d,e[d])));W.set(f,"hasDataAttrs",!0)}return e}return"object"==typeof a?this.each(function(){X.set(this,a)}):T(this,function(b){var c;if(f&&void 0===b){if(c=X.get(f,a),void 0!==c)return c;if(c=_(f,a),void 0!==c)return c}else this.each(function(){X.set(this,a,b)})},null,b,arguments.length>1,null,!0)},removeData:function(a){return this.each(function(){X.remove(this,a)})}}),r.extend({queue:function(a,b,c){var d;if(a)return b=(b||"fx")+"queue",d=W.get(a,b),c&&(!d||Array.isArray(c)?d=W.access(a,b,r.makeArray(c)):d.push(c)),d||[]},dequeue:function(a,b){b=b||"fx";var c=r.queue(a,b),d=c.length,e=c.shift(),f=r._queueHooks(a,b),g=function(){r.dequeue(a,b)};"inprogress"===e&&(e=c.shift(),d--),e&&("fx"===b&&c.unshift("inprogress"),delete f.stop,e.call(a,g,f)),!d&&f&&f.empty.fire()},_queueHooks:function(a,b){var c=b+"queueHooks";return W.get(a,c)||W.access(a,c,{empty:r.Callbacks("once memory").add(function(){W.remove(a,[b+"queue",c])})})}}),r.fn.extend({queue:function(a,b){var c=2;return"string"!=typeof a&&(b=a,a="fx",c--),arguments.length<c?r.queue(this[0],a):void 0===b?this:this.each(function(){var c=r.queue(this,a,b);r._queueHooks(this,a),"fx"===a&&"inprogress"!==c[0]&&r.dequeue(this,a)})},dequeue:function(a){return this.each(function(){r.dequeue(this,a)})},clearQueue:function(a){return this.queue(a||"fx",[])},promise:function(a,b){var c,d=1,e=r.Deferred(),f=this,g=this.length,h=function(){--d||e.resolveWith(f,[f])};"string"!=typeof a&&(b=a,a=void 0),a=a||"fx";while(g--)c=W.get(f[g],a+"queueHooks"),c&&c.empty&&(d++,c.empty.add(h));return h(),e.promise(b)}});var aa=/[+-]?(?:\d*\.|)\d+(?:[eE][+-]?\d+|)/.source,ba=new RegExp("^(?:([+-])=|)("+aa+")([a-z%]*)$","i"),ca=["Top","Right","Bottom","Left"],da=function(a,b){return a=b||a,"none"===a.style.display||""===a.style.display&&r.contains(a.ownerDocument,a)&&"none"===r.css(a,"display")},ea=function(a,b,c,d){var e,f,g={};for(f in b)g[f]=a.style[f],a.style[f]=b[f];e=c.apply(a,d||[]);for(f in b)a.style[f]=g[f];return e};function fa(a,b,c,d){var e,f=1,g=20,h=d?function(){return d.cur()}:function(){return r.css(a,b,"")},i=h(),j=c&&c[3]||(r.cssNumber[b]?"":"px"),k=(r.cssNumber[b]||"px"!==j&&+i)&&ba.exec(r.css(a,b));if(k&&k[3]!==j){j=j||k[3],c=c||[],k=+i||1;do f=f||".5",k/=f,r.style(a,b,k+j);while(f!==(f=h()/i)&&1!==f&&--g)}return c&&(k=+k||+i||0,e=c[1]?k+(c[1]+1)*c[2]:+c[2],d&&(d.unit=j,d.start=k,d.end=e)),e}var ga={};function ha(a){var b,c=a.ownerDocument,d=a.nodeName,e=ga[d];return e?e:(b=c.body.appendChild(c.createElement(d)),e=r.css(b,"display"),b.parentNode.removeChild(b),"none"===e&&(e="block"),ga[d]=e,e)}function ia(a,b){for(var c,d,e=[],f=0,g=a.length;f<g;f++)d=a[f],d.style&&(c=d.style.display,b?("none"===c&&(e[f]=W.get(d,"display")||null,e[f]||(d.style.display="")),""===d.style.display&&da(d)&&(e[f]=ha(d))):"none"!==c&&(e[f]="none",W.set(d,"display",c)));for(f=0;f<g;f++)null!=e[f]&&(a[f].style.display=e[f]);return a}r.fn.extend({show:function(){return ia(this,!0)},hide:function(){return ia(this)},toggle:function(a){return"boolean"==typeof a?a?this.show():this.hide():this.each(function(){da(this)?r(this).show():r(this).hide()})}});var ja=/^(?:checkbox|radio)$/i,ka=/<([a-z][^\/\0>\x20\t\r\n\f]+)/i,la=/^$|\/(?:java|ecma)script/i,ma={option:[1,"<select multiple='multiple'>","</select>"],thead:[1,"<table>","</table>"],col:[2,"<table><colgroup>","</colgroup></table>"],tr:[2,"<table><tbody>","</tbody></table>"],td:[3,"<table><tbody><tr>","</tr></tbody></table>"],_default:[0,"",""]};ma.optgroup=ma.option,ma.tbody=ma.tfoot=ma.colgroup=ma.caption=ma.thead,ma.th=ma.td;function na(a,b){var c;return c="undefined"!=typeof a.getElementsByTagName?a.getElementsByTagName(b||"*"):"undefined"!=typeof a.querySelectorAll?a.querySelectorAll(b||"*"):[],void 0===b||b&&B(a,b)?r.merge([a],c):c}function oa(a,b){for(var c=0,d=a.length;c<d;c++)W.set(a[c],"globalEval",!b||W.get(b[c],"globalEval"))}var pa=/<|&#?\w+;/;function qa(a,b,c,d,e){for(var f,g,h,i,j,k,l=b.createDocumentFragment(),m=[],n=0,o=a.length;n<o;n++)if(f=a[n],f||0===f)if("object"===r.type(f))r.merge(m,f.nodeType?[f]:f);else if(pa.test(f)){g=g||l.appendChild(b.createElement("div")),h=(ka.exec(f)||["",""])[1].toLowerCase(),i=ma[h]||ma._default,g.innerHTML=i[1]+r.htmlPrefilter(f)+i[2],k=i[0];while(k--)g=g.lastChild;r.merge(m,g.childNodes),g=l.firstChild,g.textContent=""}else m.push(b.createTextNode(f));l.textContent="",n=0;while(f=m[n++])if(d&&r.inArray(f,d)>-1)e&&e.push(f);else if(j=r.contains(f.ownerDocument,f),g=na(l.appendChild(f),"script"),j&&oa(g),c){k=0;while(f=g[k++])la.test(f.type||"")&&c.push(f)}return l}!function(){var a=d.createDocumentFragment(),b=a.appendChild(d.createElement("div")),c=d.createElement("input");c.setAttribute("type","radio"),c.setAttribute("checked","checked"),c.setAttribute("name","t"),b.appendChild(c),o.checkClone=b.cloneNode(!0).cloneNode(!0).lastChild.checked,b.innerHTML="<textarea>x</textarea>",o.noCloneChecked=!!b.cloneNode(!0).lastChild.defaultValue}();var ra=d.documentElement,sa=/^key/,ta=/^(?:mouse|pointer|contextmenu|drag|drop)|click/,ua=/^([^.]*)(?:\.(.+)|)/;function va(){return!0}function wa(){return!1}function xa(){try{return d.activeElement}catch(a){}}function ya(a,b,c,d,e,f){var g,h;if("object"==typeof b){"string"!=typeof c&&(d=d||c,c=void 0);for(h in b)ya(a,h,c,d,b[h],f);return a}if(null==d&&null==e?(e=c,d=c=void 0):null==e&&("string"==typeof c?(e=d,d=void 0):(e=d,d=c,c=void 0)),e===!1)e=wa;else if(!e)return a;return 1===f&&(g=e,e=function(a){return r().off(a),g.apply(this,arguments)},e.guid=g.guid||(g.guid=r.guid++)),a.each(function(){r.event.add(this,b,e,d,c)})}r.event={global:{},add:function(a,b,c,d,e){var f,g,h,i,j,k,l,m,n,o,p,q=W.get(a);if(q){c.handler&&(f=c,c=f.handler,e=f.selector),e&&r.find.matchesSelector(ra,e),c.guid||(c.guid=r.guid++),(i=q.events)||(i=q.events={}),(g=q.handle)||(g=q.handle=function(b){return"undefined"!=typeof r&&r.event.triggered!==b.type?r.event.dispatch.apply(a,arguments):void 0}),b=(b||"").match(L)||[""],j=b.length;while(j--)h=ua.exec(b[j])||[],n=p=h[1],o=(h[2]||"").split(".").sort(),n&&(l=r.event.special[n]||{},n=(e?l.delegateType:l.bindType)||n,l=r.event.special[n]||{},k=r.extend({type:n,origType:p,data:d,handler:c,guid:c.guid,selector:e,needsContext:e&&r.expr.match.needsContext.test(e),namespace:o.join(".")},f),(m=i[n])||(m=i[n]=[],m.delegateCount=0,l.setup&&l.setup.call(a,d,o,g)!==!1||a.addEventListener&&a.addEventListener(n,g)),l.add&&(l.add.call(a,k),k.handler.guid||(k.handler.guid=c.guid)),e?m.splice(m.delegateCount++,0,k):m.push(k),r.event.global[n]=!0)}},remove:function(a,b,c,d,e){var f,g,h,i,j,k,l,m,n,o,p,q=W.hasData(a)&&W.get(a);if(q&&(i=q.events)){b=(b||"").match(L)||[""],j=b.length;while(j--)if(h=ua.exec(b[j])||[],n=p=h[1],o=(h[2]||"").split(".").sort(),n){l=r.event.special[n]||{},n=(d?l.delegateType:l.bindType)||n,m=i[n]||[],h=h[2]&&new RegExp("(^|\\.)"+o.join("\\.(?:.*\\.|)")+"(\\.|$)"),g=f=m.length;while(f--)k=m[f],!e&&p!==k.origType||c&&c.guid!==k.guid||h&&!h.test(k.namespace)||d&&d!==k.selector&&("**"!==d||!k.selector)||(m.splice(f,1),k.selector&&m.delegateCount--,l.remove&&l.remove.call(a,k));g&&!m.length&&(l.teardown&&l.teardown.call(a,o,q.handle)!==!1||r.removeEvent(a,n,q.handle),delete i[n])}else for(n in i)r.event.remove(a,n+b[j],c,d,!0);r.isEmptyObject(i)&&W.remove(a,"handle events")}},dispatch:function(a){var b=r.event.fix(a),c,d,e,f,g,h,i=new Array(arguments.length),j=(W.get(this,"events")||{})[b.type]||[],k=r.event.special[b.type]||{};for(i[0]=b,c=1;c<arguments.length;c++)i[c]=arguments[c];if(b.delegateTarget=this,!k.preDispatch||k.preDispatch.call(this,b)!==!1){h=r.event.handlers.call(this,b,j),c=0;while((f=h[c++])&&!b.isPropagationStopped()){b.currentTarget=f.elem,d=0;while((g=f.handlers[d++])&&!b.isImmediatePropagationStopped())b.rnamespace&&!b.rnamespace.test(g.namespace)||(b.handleObj=g,b.data=g.data,e=((r.event.special[g.origType]||{}).handle||g.handler).apply(f.elem,i),void 0!==e&&(b.result=e)===!1&&(b.preventDefault(),b.stopPropagation()))}return k.postDispatch&&k.postDispatch.call(this,b),b.result}},handlers:function(a,b){var c,d,e,f,g,h=[],i=b.delegateCount,j=a.target;if(i&&j.nodeType&&!("click"===a.type&&a.button>=1))for(;j!==this;j=j.parentNode||this)if(1===j.nodeType&&("click"!==a.type||j.disabled!==!0)){for(f=[],g={},c=0;c<i;c++)d=b[c],e=d.selector+" ",void 0===g[e]&&(g[e]=d.needsContext?r(e,this).index(j)>-1:r.find(e,this,null,[j]).length),g[e]&&f.push(d);f.length&&h.push({elem:j,handlers:f})}return j=this,i<b.length&&h.push({elem:j,handlers:b.slice(i)}),h},addProp:function(a,b){Object.defineProperty(r.Event.prototype,a,{enumerable:!0,configurable:!0,get:r.isFunction(b)?function(){if(this.originalEvent)return b(this.originalEvent)}:function(){if(this.originalEvent)return this.originalEvent[a]},set:function(b){Object.defineProperty(this,a,{enumerable:!0,configurable:!0,writable:!0,value:b})}})},fix:function(a){return a[r.expando]?a:new r.Event(a)},special:{load:{noBubble:!0},focus:{trigger:function(){if(this!==xa()&&this.focus)return this.focus(),!1},delegateType:"focusin"},blur:{trigger:function(){if(this===xa()&&this.blur)return this.blur(),!1},delegateType:"focusout"},click:{trigger:function(){if("checkbox"===this.type&&this.click&&B(this,"input"))return this.click(),!1},_default:function(a){return B(a.target,"a")}},beforeunload:{postDispatch:function(a){void 0!==a.result&&a.originalEvent&&(a.originalEvent.returnValue=a.result)}}}},r.removeEvent=function(a,b,c){a.removeEventListener&&a.removeEventListener(b,c)},r.Event=function(a,b){return this instanceof r.Event?(a&&a.type?(this.originalEvent=a,this.type=a.type,this.isDefaultPrevented=a.defaultPrevented||void 0===a.defaultPrevented&&a.returnValue===!1?va:wa,this.target=a.target&&3===a.target.nodeType?a.target.parentNode:a.target,this.currentTarget=a.currentTarget,this.relatedTarget=a.relatedTarget):this.type=a,b&&r.extend(this,b),this.timeStamp=a&&a.timeStamp||r.now(),void(this[r.expando]=!0)):new r.Event(a,b)},r.Event.prototype={constructor:r.Event,isDefaultPrevented:wa,isPropagationStopped:wa,isImmediatePropagationStopped:wa,isSimulated:!1,preventDefault:function(){var a=this.originalEvent;this.isDefaultPrevented=va,a&&!this.isSimulated&&a.preventDefault()},stopPropagation:function(){var a=this.originalEvent;this.isPropagationStopped=va,a&&!this.isSimulated&&a.stopPropagation()},stopImmediatePropagation:function(){var a=this.originalEvent;this.isImmediatePropagationStopped=va,a&&!this.isSimulated&&a.stopImmediatePropagation(),this.stopPropagation()}},r.each({altKey:!0,bubbles:!0,cancelable:!0,changedTouches:!0,ctrlKey:!0,detail:!0,eventPhase:!0,metaKey:!0,pageX:!0,pageY:!0,shiftKey:!0,view:!0,"char":!0,charCode:!0,key:!0,keyCode:!0,button:!0,buttons:!0,clientX:!0,clientY:!0,offsetX:!0,offsetY:!0,pointerId:!0,pointerType:!0,screenX:!0,screenY:!0,targetTouches:!0,toElement:!0,touches:!0,which:function(a){var b=a.button;return null==a.which&&sa.test(a.type)?null!=a.charCode?a.charCode:a.keyCode:!a.which&&void 0!==b&&ta.test(a.type)?1&b?1:2&b?3:4&b?2:0:a.which}},r.event.addProp),r.each({mouseenter:"mouseover",mouseleave:"mouseout",pointerenter:"pointerover",pointerleave:"pointerout"},function(a,b){r.event.special[a]={delegateType:b,bindType:b,handle:function(a){var c,d=this,e=a.relatedTarget,f=a.handleObj;return e&&(e===d||r.contains(d,e))||(a.type=f.origType,c=f.handler.apply(this,arguments),a.type=b),c}}}),r.fn.extend({on:function(a,b,c,d){return ya(this,a,b,c,d)},one:function(a,b,c,d){return ya(this,a,b,c,d,1)},off:function(a,b,c){var d,e;if(a&&a.preventDefault&&a.handleObj)return d=a.handleObj,r(a.delegateTarget).off(d.namespace?d.origType+"."+d.namespace:d.origType,d.selector,d.handler),this;if("object"==typeof a){for(e in a)this.off(e,b,a[e]);return this}return b!==!1&&"function"!=typeof b||(c=b,b=void 0),c===!1&&(c=wa),this.each(function(){r.event.remove(this,a,c,b)})}});var za=/<(?!area|br|col|embed|hr|img|input|link|meta|param)(([a-z][^\/\0>\x20\t\r\n\f]*)[^>]*)\/>/gi,Aa=/<script|<style|<link/i,Ba=/checked\s*(?:[^=]|=\s*.checked.)/i,Ca=/^true\/(.*)/,Da=/^\s*<!(?:\[CDATA\[|--)|(?:\]\]|--)>\s*$/g;function Ea(a,b){return B(a,"table")&&B(11!==b.nodeType?b:b.firstChild,"tr")?r(">tbody",a)[0]||a:a}function Fa(a){return a.type=(null!==a.getAttribute("type"))+"/"+a.type,a}function Ga(a){var b=Ca.exec(a.type);return b?a.type=b[1]:a.removeAttribute("type"),a}function Ha(a,b){var c,d,e,f,g,h,i,j;if(1===b.nodeType){if(W.hasData(a)&&(f=W.access(a),g=W.set(b,f),j=f.events)){delete g.handle,g.events={};for(e in j)for(c=0,d=j[e].length;c<d;c++)r.event.add(b,e,j[e][c])}X.hasData(a)&&(h=X.access(a),i=r.extend({},h),X.set(b,i))}}function Ia(a,b){var c=b.nodeName.toLowerCase();"input"===c&&ja.test(a.type)?b.checked=a.checked:"input"!==c&&"textarea"!==c||(b.defaultValue=a.defaultValue)}function Ja(a,b,c,d){b=g.apply([],b);var e,f,h,i,j,k,l=0,m=a.length,n=m-1,q=b[0],s=r.isFunction(q);if(s||m>1&&"string"==typeof q&&!o.checkClone&&Ba.test(q))return a.each(function(e){var f=a.eq(e);s&&(b[0]=q.call(this,e,f.html())),Ja(f,b,c,d)});if(m&&(e=qa(b,a[0].ownerDocument,!1,a,d),f=e.firstChild,1===e.childNodes.length&&(e=f),f||d)){for(h=r.map(na(e,"script"),Fa),i=h.length;l<m;l++)j=e,l!==n&&(j=r.clone(j,!0,!0),i&&r.merge(h,na(j,"script"))),c.call(a[l],j,l);if(i)for(k=h[h.length-1].ownerDocument,r.map(h,Ga),l=0;l<i;l++)j=h[l],la.test(j.type||"")&&!W.access(j,"globalEval")&&r.contains(k,j)&&(j.src?r._evalUrl&&r._evalUrl(j.src):p(j.textContent.replace(Da,""),k))}return a}function Ka(a,b,c){for(var d,e=b?r.filter(b,a):a,f=0;null!=(d=e[f]);f++)c||1!==d.nodeType||r.cleanData(na(d)),d.parentNode&&(c&&r.contains(d.ownerDocument,d)&&oa(na(d,"script")),d.parentNode.removeChild(d));return a}r.extend({htmlPrefilter:function(a){return a.replace(za,"<$1></$2>")},clone:function(a,b,c){var d,e,f,g,h=a.cloneNode(!0),i=r.contains(a.ownerDocument,a);if(!(o.noCloneChecked||1!==a.nodeType&&11!==a.nodeType||r.isXMLDoc(a)))for(g=na(h),f=na(a),d=0,e=f.length;d<e;d++)Ia(f[d],g[d]);if(b)if(c)for(f=f||na(a),g=g||na(h),d=0,e=f.length;d<e;d++)Ha(f[d],g[d]);else Ha(a,h);return g=na(h,"script"),g.length>0&&oa(g,!i&&na(a,"script")),h},cleanData:function(a){for(var b,c,d,e=r.event.special,f=0;void 0!==(c=a[f]);f++)if(U(c)){if(b=c[W.expando]){if(b.events)for(d in b.events)e[d]?r.event.remove(c,d):r.removeEvent(c,d,b.handle);c[W.expando]=void 0}c[X.expando]&&(c[X.expando]=void 0)}}}),r.fn.extend({detach:function(a){return Ka(this,a,!0)},remove:function(a){return Ka(this,a)},text:function(a){return T(this,function(a){return void 0===a?r.text(this):this.empty().each(function(){1!==this.nodeType&&11!==this.nodeType&&9!==this.nodeType||(this.textContent=a)})},null,a,arguments.length)},append:function(){return Ja(this,arguments,function(a){if(1===this.nodeType||11===this.nodeType||9===this.nodeType){var b=Ea(this,a);b.appendChild(a)}})},prepend:function(){return Ja(this,arguments,function(a){if(1===this.nodeType||11===this.nodeType||9===this.nodeType){var b=Ea(this,a);b.insertBefore(a,b.firstChild)}})},before:function(){return Ja(this,arguments,function(a){this.parentNode&&this.parentNode.insertBefore(a,this)})},after:function(){return Ja(this,arguments,function(a){this.parentNode&&this.parentNode.insertBefore(a,this.nextSibling)})},empty:function(){for(var a,b=0;null!=(a=this[b]);b++)1===a.nodeType&&(r.cleanData(na(a,!1)),a.textContent="");return this},clone:function(a,b){return a=null!=a&&a,b=null==b?a:b,this.map(function(){return r.clone(this,a,b)})},html:function(a){return T(this,function(a){var b=this[0]||{},c=0,d=this.length;if(void 0===a&&1===b.nodeType)return b.innerHTML;if("string"==typeof a&&!Aa.test(a)&&!ma[(ka.exec(a)||["",""])[1].toLowerCase()]){a=r.htmlPrefilter(a);try{for(;c<d;c++)b=this[c]||{},1===b.nodeType&&(r.cleanData(na(b,!1)),b.innerHTML=a);b=0}catch(e){}}b&&this.empty().append(a)},null,a,arguments.length)},replaceWith:function(){var a=[];return Ja(this,arguments,function(b){var c=this.parentNode;r.inArray(this,a)<0&&(r.cleanData(na(this)),c&&c.replaceChild(b,this))},a)}}),r.each({appendTo:"append",prependTo:"prepend",insertBefore:"before",insertAfter:"after",replaceAll:"replaceWith"},function(a,b){r.fn[a]=function(a){for(var c,d=[],e=r(a),f=e.length-1,g=0;g<=f;g++)c=g===f?this:this.clone(!0),r(e[g])[b](c),h.apply(d,c.get());return this.pushStack(d)}});var La=/^margin/,Ma=new RegExp("^("+aa+")(?!px)[a-z%]+$","i"),Na=function(b){var c=b.ownerDocument.defaultView;return c&&c.opener||(c=a),c.getComputedStyle(b)};!function(){function b(){if(i){i.style.cssText="box-sizing:border-box;position:relative;display:block;margin:auto;border:1px;padding:1px;top:1%;width:50%",i.innerHTML="",ra.appendChild(h);var b=a.getComputedStyle(i);c="1%"!==b.top,g="2px"===b.marginLeft,e="4px"===b.width,i.style.marginRight="50%",f="4px"===b.marginRight,ra.removeChild(h),i=null}}var c,e,f,g,h=d.createElement("div"),i=d.createElement("div");i.style&&(i.style.backgroundClip="content-box",i.cloneNode(!0).style.backgroundClip="",o.clearCloneStyle="content-box"===i.style.backgroundClip,h.style.cssText="border:0;width:8px;height:0;top:0;left:-9999px;padding:0;margin-top:1px;position:absolute",h.appendChild(i),r.extend(o,{pixelPosition:function(){return b(),c},boxSizingReliable:function(){return b(),e},pixelMarginRight:function(){return b(),f},reliableMarginLeft:function(){return b(),g}}))}();function Oa(a,b,c){var d,e,f,g,h=a.style;return c=c||Na(a),c&&(g=c.getPropertyValue(b)||c[b],""!==g||r.contains(a.ownerDocument,a)||(g=r.style(a,b)),!o.pixelMarginRight()&&Ma.test(g)&&La.test(b)&&(d=h.width,e=h.minWidth,f=h.maxWidth,h.minWidth=h.maxWidth=h.width=g,g=c.width,h.width=d,h.minWidth=e,h.maxWidth=f)),void 0!==g?g+"":g}function Pa(a,b){return{get:function(){return a()?void delete this.get:(this.get=b).apply(this,arguments)}}}var Qa=/^(none|table(?!-c[ea]).+)/,Ra=/^--/,Sa={position:"absolute",visibility:"hidden",display:"block"},Ta={letterSpacing:"0",fontWeight:"400"},Ua=["Webkit","Moz","ms"],Va=d.createElement("div").style;function Wa(a){if(a in Va)return a;var b=a[0].toUpperCase()+a.slice(1),c=Ua.length;while(c--)if(a=Ua[c]+b,a in Va)return a}function Xa(a){var b=r.cssProps[a];return b||(b=r.cssProps[a]=Wa(a)||a),b}function Ya(a,b,c){var d=ba.exec(b);return d?Math.max(0,d[2]-(c||0))+(d[3]||"px"):b}function Za(a,b,c,d,e){var f,g=0;for(f=c===(d?"border":"content")?4:"width"===b?1:0;f<4;f+=2)"margin"===c&&(g+=r.css(a,c+ca[f],!0,e)),d?("content"===c&&(g-=r.css(a,"padding"+ca[f],!0,e)),"margin"!==c&&(g-=r.css(a,"border"+ca[f]+"Width",!0,e))):(g+=r.css(a,"padding"+ca[f],!0,e),"padding"!==c&&(g+=r.css(a,"border"+ca[f]+"Width",!0,e)));return g}function $a(a,b,c){var d,e=Na(a),f=Oa(a,b,e),g="border-box"===r.css(a,"boxSizing",!1,e);return Ma.test(f)?f:(d=g&&(o.boxSizingReliable()||f===a.style[b]),"auto"===f&&(f=a["offset"+b[0].toUpperCase()+b.slice(1)]),f=parseFloat(f)||0,f+Za(a,b,c||(g?"border":"content"),d,e)+"px")}r.extend({cssHooks:{opacity:{get:function(a,b){if(b){var c=Oa(a,"opacity");return""===c?"1":c}}}},cssNumber:{animationIterationCount:!0,columnCount:!0,fillOpacity:!0,flexGrow:!0,flexShrink:!0,fontWeight:!0,lineHeight:!0,opacity:!0,order:!0,orphans:!0,widows:!0,zIndex:!0,zoom:!0},cssProps:{"float":"cssFloat"},style:function(a,b,c,d){if(a&&3!==a.nodeType&&8!==a.nodeType&&a.style){var e,f,g,h=r.camelCase(b),i=Ra.test(b),j=a.style;return i||(b=Xa(h)),g=r.cssHooks[b]||r.cssHooks[h],void 0===c?g&&"get"in g&&void 0!==(e=g.get(a,!1,d))?e:j[b]:(f=typeof c,"string"===f&&(e=ba.exec(c))&&e[1]&&(c=fa(a,b,e),f="number"),null!=c&&c===c&&("number"===f&&(c+=e&&e[3]||(r.cssNumber[h]?"":"px")),o.clearCloneStyle||""!==c||0!==b.indexOf("background")||(j[b]="inherit"),g&&"set"in g&&void 0===(c=g.set(a,c,d))||(i?j.setProperty(b,c):j[b]=c)),void 0)}},css:function(a,b,c,d){var e,f,g,h=r.camelCase(b),i=Ra.test(b);return i||(b=Xa(h)),g=r.cssHooks[b]||r.cssHooks[h],g&&"get"in g&&(e=g.get(a,!0,c)),void 0===e&&(e=Oa(a,b,d)),"normal"===e&&b in Ta&&(e=Ta[b]),""===c||c?(f=parseFloat(e),c===!0||isFinite(f)?f||0:e):e}}),r.each(["height","width"],function(a,b){r.cssHooks[b]={get:function(a,c,d){if(c)return!Qa.test(r.css(a,"display"))||a.getClientRects().length&&a.getBoundingClientRect().width?$a(a,b,d):ea(a,Sa,function(){return $a(a,b,d)})},set:function(a,c,d){var e,f=d&&Na(a),g=d&&Za(a,b,d,"border-box"===r.css(a,"boxSizing",!1,f),f);return g&&(e=ba.exec(c))&&"px"!==(e[3]||"px")&&(a.style[b]=c,c=r.css(a,b)),Ya(a,c,g)}}}),r.cssHooks.marginLeft=Pa(o.reliableMarginLeft,function(a,b){if(b)return(parseFloat(Oa(a,"marginLeft"))||a.getBoundingClientRect().left-ea(a,{marginLeft:0},function(){return a.getBoundingClientRect().left}))+"px"}),r.each({margin:"",padding:"",border:"Width"},function(a,b){r.cssHooks[a+b]={expand:function(c){for(var d=0,e={},f="string"==typeof c?c.split(" "):[c];d<4;d++)e[a+ca[d]+b]=f[d]||f[d-2]||f[0];return e}},La.test(a)||(r.cssHooks[a+b].set=Ya)}),r.fn.extend({css:function(a,b){return T(this,function(a,b,c){var d,e,f={},g=0;if(Array.isArray(b)){for(d=Na(a),e=b.length;g<e;g++)f[b[g]]=r.css(a,b[g],!1,d);return f}return void 0!==c?r.style(a,b,c):r.css(a,b)},a,b,arguments.length>1)}});function _a(a,b,c,d,e){return new _a.prototype.init(a,b,c,d,e)}r.Tween=_a,_a.prototype={constructor:_a,init:function(a,b,c,d,e,f){this.elem=a,this.prop=c,this.easing=e||r.easing._default,this.options=b,this.start=this.now=this.cur(),this.end=d,this.unit=f||(r.cssNumber[c]?"":"px")},cur:function(){var a=_a.propHooks[this.prop];return a&&a.get?a.get(this):_a.propHooks._default.get(this)},run:function(a){var b,c=_a.propHooks[this.prop];return this.options.duration?this.pos=b=r.easing[this.easing](a,this.options.duration*a,0,1,this.options.duration):this.pos=b=a,this.now=(this.end-this.start)*b+this.start,this.options.step&&this.options.step.call(this.elem,this.now,this),c&&c.set?c.set(this):_a.propHooks._default.set(this),this}},_a.prototype.init.prototype=_a.prototype,_a.propHooks={_default:{get:function(a){var b;return 1!==a.elem.nodeType||null!=a.elem[a.prop]&&null==a.elem.style[a.prop]?a.elem[a.prop]:(b=r.css(a.elem,a.prop,""),b&&"auto"!==b?b:0)},set:function(a){r.fx.step[a.prop]?r.fx.step[a.prop](a):1!==a.elem.nodeType||null==a.elem.style[r.cssProps[a.prop]]&&!r.cssHooks[a.prop]?a.elem[a.prop]=a.now:r.style(a.elem,a.prop,a.now+a.unit)}}},_a.propHooks.scrollTop=_a.propHooks.scrollLeft={set:function(a){a.elem.nodeType&&a.elem.parentNode&&(a.elem[a.prop]=a.now)}},r.easing={linear:function(a){return a},swing:function(a){return.5-Math.cos(a*Math.PI)/2},_default:"swing"},r.fx=_a.prototype.init,r.fx.step={};var ab,bb,cb=/^(?:toggle|show|hide)$/,db=/queueHooks$/;function eb(){bb&&(d.hidden===!1&&a.requestAnimationFrame?a.requestAnimationFrame(eb):a.setTimeout(eb,r.fx.interval),r.fx.tick())}function fb(){return a.setTimeout(function(){ab=void 0}),ab=r.now()}function gb(a,b){var c,d=0,e={height:a};for(b=b?1:0;d<4;d+=2-b)c=ca[d],e["margin"+c]=e["padding"+c]=a;return b&&(e.opacity=e.width=a),e}function hb(a,b,c){for(var d,e=(kb.tweeners[b]||[]).concat(kb.tweeners["*"]),f=0,g=e.length;f<g;f++)if(d=e[f].call(c,b,a))return d}function ib(a,b,c){var d,e,f,g,h,i,j,k,l="width"in b||"height"in b,m=this,n={},o=a.style,p=a.nodeType&&da(a),q=W.get(a,"fxshow");c.queue||(g=r._queueHooks(a,"fx"),null==g.unqueued&&(g.unqueued=0,h=g.empty.fire,g.empty.fire=function(){g.unqueued||h()}),g.unqueued++,m.always(function(){m.always(function(){g.unqueued--,r.queue(a,"fx").length||g.empty.fire()})}));for(d in b)if(e=b[d],cb.test(e)){if(delete b[d],f=f||"toggle"===e,e===(p?"hide":"show")){if("show"!==e||!q||void 0===q[d])continue;p=!0}n[d]=q&&q[d]||r.style(a,d)}if(i=!r.isEmptyObject(b),i||!r.isEmptyObject(n)){l&&1===a.nodeType&&(c.overflow=[o.overflow,o.overflowX,o.overflowY],j=q&&q.display,null==j&&(j=W.get(a,"display")),k=r.css(a,"display"),"none"===k&&(j?k=j:(ia([a],!0),j=a.style.display||j,k=r.css(a,"display"),ia([a]))),("inline"===k||"inline-block"===k&&null!=j)&&"none"===r.css(a,"float")&&(i||(m.done(function(){o.display=j}),null==j&&(k=o.display,j="none"===k?"":k)),o.display="inline-block")),c.overflow&&(o.overflow="hidden",m.always(function(){o.overflow=c.overflow[0],o.overflowX=c.overflow[1],o.overflowY=c.overflow[2]})),i=!1;for(d in n)i||(q?"hidden"in q&&(p=q.hidden):q=W.access(a,"fxshow",{display:j}),f&&(q.hidden=!p),p&&ia([a],!0),m.done(function(){p||ia([a]),W.remove(a,"fxshow");for(d in n)r.style(a,d,n[d])})),i=hb(p?q[d]:0,d,m),d in q||(q[d]=i.start,p&&(i.end=i.start,i.start=0))}}function jb(a,b){var c,d,e,f,g;for(c in a)if(d=r.camelCase(c),e=b[d],f=a[c],Array.isArray(f)&&(e=f[1],f=a[c]=f[0]),c!==d&&(a[d]=f,delete a[c]),g=r.cssHooks[d],g&&"expand"in g){f=g.expand(f),delete a[d];for(c in f)c in a||(a[c]=f[c],b[c]=e)}else b[d]=e}function kb(a,b,c){var d,e,f=0,g=kb.prefilters.length,h=r.Deferred().always(function(){delete i.elem}),i=function(){if(e)return!1;for(var b=ab||fb(),c=Math.max(0,j.startTime+j.duration-b),d=c/j.duration||0,f=1-d,g=0,i=j.tweens.length;g<i;g++)j.tweens[g].run(f);return h.notifyWith(a,[j,f,c]),f<1&&i?c:(i||h.notifyWith(a,[j,1,0]),h.resolveWith(a,[j]),!1)},j=h.promise({elem:a,props:r.extend({},b),opts:r.extend(!0,{specialEasing:{},easing:r.easing._default},c),originalProperties:b,originalOptions:c,startTime:ab||fb(),duration:c.duration,tweens:[],createTween:function(b,c){var d=r.Tween(a,j.opts,b,c,j.opts.specialEasing[b]||j.opts.easing);return j.tweens.push(d),d},stop:function(b){var c=0,d=b?j.tweens.length:0;if(e)return this;for(e=!0;c<d;c++)j.tweens[c].run(1);return b?(h.notifyWith(a,[j,1,0]),h.resolveWith(a,[j,b])):h.rejectWith(a,[j,b]),this}}),k=j.props;for(jb(k,j.opts.specialEasing);f<g;f++)if(d=kb.prefilters[f].call(j,a,k,j.opts))return r.isFunction(d.stop)&&(r._queueHooks(j.elem,j.opts.queue).stop=r.proxy(d.stop,d)),d;return r.map(k,hb,j),r.isFunction(j.opts.start)&&j.opts.start.call(a,j),j.progress(j.opts.progress).done(j.opts.done,j.opts.complete).fail(j.opts.fail).always(j.opts.always),r.fx.timer(r.extend(i,{elem:a,anim:j,queue:j.opts.queue})),j}r.Animation=r.extend(kb,{tweeners:{"*":[function(a,b){var c=this.createTween(a,b);return fa(c.elem,a,ba.exec(b),c),c}]},tweener:function(a,b){r.isFunction(a)?(b=a,a=["*"]):a=a.match(L);for(var c,d=0,e=a.length;d<e;d++)c=a[d],kb.tweeners[c]=kb.tweeners[c]||[],kb.tweeners[c].unshift(b)},prefilters:[ib],prefilter:function(a,b){b?kb.prefilters.unshift(a):kb.prefilters.push(a)}}),r.speed=function(a,b,c){var d=a&&"object"==typeof a?r.extend({},a):{complete:c||!c&&b||r.isFunction(a)&&a,duration:a,easing:c&&b||b&&!r.isFunction(b)&&b};return r.fx.off?d.duration=0:"number"!=typeof d.duration&&(d.duration in r.fx.speeds?d.duration=r.fx.speeds[d.duration]:d.duration=r.fx.speeds._default),null!=d.queue&&d.queue!==!0||(d.queue="fx"),d.old=d.complete,d.complete=function(){r.isFunction(d.old)&&d.old.call(this),d.queue&&r.dequeue(this,d.queue)},d},r.fn.extend({fadeTo:function(a,b,c,d){return this.filter(da).css("opacity",0).show().end().animate({opacity:b},a,c,d)},animate:function(a,b,c,d){var e=r.isEmptyObject(a),f=r.speed(b,c,d),g=function(){var b=kb(this,r.extend({},a),f);(e||W.get(this,"finish"))&&b.stop(!0)};return g.finish=g,e||f.queue===!1?this.each(g):this.queue(f.queue,g)},stop:function(a,b,c){var d=function(a){var b=a.stop;delete a.stop,b(c)};return"string"!=typeof a&&(c=b,b=a,a=void 0),b&&a!==!1&&this.queue(a||"fx",[]),this.each(function(){var b=!0,e=null!=a&&a+"queueHooks",f=r.timers,g=W.get(this);if(e)g[e]&&g[e].stop&&d(g[e]);else for(e in g)g[e]&&g[e].stop&&db.test(e)&&d(g[e]);for(e=f.length;e--;)f[e].elem!==this||null!=a&&f[e].queue!==a||(f[e].anim.stop(c),b=!1,f.splice(e,1));!b&&c||r.dequeue(this,a)})},finish:function(a){return a!==!1&&(a=a||"fx"),this.each(function(){var b,c=W.get(this),d=c[a+"queue"],e=c[a+"queueHooks"],f=r.timers,g=d?d.length:0;for(c.finish=!0,r.queue(this,a,[]),e&&e.stop&&e.stop.call(this,!0),b=f.length;b--;)f[b].elem===this&&f[b].queue===a&&(f[b].anim.stop(!0),f.splice(b,1));for(b=0;b<g;b++)d[b]&&d[b].finish&&d[b].finish.call(this);delete c.finish})}}),r.each(["toggle","show","hide"],function(a,b){var c=r.fn[b];r.fn[b]=function(a,d,e){return null==a||"boolean"==typeof a?c.apply(this,arguments):this.animate(gb(b,!0),a,d,e)}}),r.each({slideDown:gb("show"),slideUp:gb("hide"),slideToggle:gb("toggle"),fadeIn:{opacity:"show"},fadeOut:{opacity:"hide"},fadeToggle:{opacity:"toggle"}},function(a,b){r.fn[a]=function(a,c,d){return this.animate(b,a,c,d)}}),r.timers=[],r.fx.tick=function(){var a,b=0,c=r.timers;for(ab=r.now();b<c.length;b++)a=c[b],a()||c[b]!==a||c.splice(b--,1);c.length||r.fx.stop(),ab=void 0},r.fx.timer=function(a){r.timers.push(a),r.fx.start()},r.fx.interval=13,r.fx.start=function(){bb||(bb=!0,eb())},r.fx.stop=function(){bb=null},r.fx.speeds={slow:600,fast:200,_default:400},r.fn.delay=function(b,c){return b=r.fx?r.fx.speeds[b]||b:b,c=c||"fx",this.queue(c,function(c,d){var e=a.setTimeout(c,b);d.stop=function(){a.clearTimeout(e)}})},function(){var a=d.createElement("input"),b=d.createElement("select"),c=b.appendChild(d.createElement("option"));a.type="checkbox",o.checkOn=""!==a.value,o.optSelected=c.selected,a=d.createElement("input"),a.value="t",a.type="radio",o.radioValue="t"===a.value}();var lb,mb=r.expr.attrHandle;r.fn.extend({attr:function(a,b){return T(this,r.attr,a,b,arguments.length>1)},removeAttr:function(a){return this.each(function(){r.removeAttr(this,a)})}}),r.extend({attr:function(a,b,c){var d,e,f=a.nodeType;if(3!==f&&8!==f&&2!==f)return"undefined"==typeof a.getAttribute?r.prop(a,b,c):(1===f&&r.isXMLDoc(a)||(e=r.attrHooks[b.toLowerCase()]||(r.expr.match.bool.test(b)?lb:void 0)),void 0!==c?null===c?void r.removeAttr(a,b):e&&"set"in e&&void 0!==(d=e.set(a,c,b))?d:(a.setAttribute(b,c+""),c):e&&"get"in e&&null!==(d=e.get(a,b))?d:(d=r.find.attr(a,b),
null==d?void 0:d))},attrHooks:{type:{set:function(a,b){if(!o.radioValue&&"radio"===b&&B(a,"input")){var c=a.value;return a.setAttribute("type",b),c&&(a.value=c),b}}}},removeAttr:function(a,b){var c,d=0,e=b&&b.match(L);if(e&&1===a.nodeType)while(c=e[d++])a.removeAttribute(c)}}),lb={set:function(a,b,c){return b===!1?r.removeAttr(a,c):a.setAttribute(c,c),c}},r.each(r.expr.match.bool.source.match(/\w+/g),function(a,b){var c=mb[b]||r.find.attr;mb[b]=function(a,b,d){var e,f,g=b.toLowerCase();return d||(f=mb[g],mb[g]=e,e=null!=c(a,b,d)?g:null,mb[g]=f),e}});var nb=/^(?:input|select|textarea|button)$/i,ob=/^(?:a|area)$/i;r.fn.extend({prop:function(a,b){return T(this,r.prop,a,b,arguments.length>1)},removeProp:function(a){return this.each(function(){delete this[r.propFix[a]||a]})}}),r.extend({prop:function(a,b,c){var d,e,f=a.nodeType;if(3!==f&&8!==f&&2!==f)return 1===f&&r.isXMLDoc(a)||(b=r.propFix[b]||b,e=r.propHooks[b]),void 0!==c?e&&"set"in e&&void 0!==(d=e.set(a,c,b))?d:a[b]=c:e&&"get"in e&&null!==(d=e.get(a,b))?d:a[b]},propHooks:{tabIndex:{get:function(a){var b=r.find.attr(a,"tabindex");return b?parseInt(b,10):nb.test(a.nodeName)||ob.test(a.nodeName)&&a.href?0:-1}}},propFix:{"for":"htmlFor","class":"className"}}),o.optSelected||(r.propHooks.selected={get:function(a){var b=a.parentNode;return b&&b.parentNode&&b.parentNode.selectedIndex,null},set:function(a){var b=a.parentNode;b&&(b.selectedIndex,b.parentNode&&b.parentNode.selectedIndex)}}),r.each(["tabIndex","readOnly","maxLength","cellSpacing","cellPadding","rowSpan","colSpan","useMap","frameBorder","contentEditable"],function(){r.propFix[this.toLowerCase()]=this});function pb(a){var b=a.match(L)||[];return b.join(" ")}function qb(a){return a.getAttribute&&a.getAttribute("class")||""}r.fn.extend({addClass:function(a){var b,c,d,e,f,g,h,i=0;if(r.isFunction(a))return this.each(function(b){r(this).addClass(a.call(this,b,qb(this)))});if("string"==typeof a&&a){b=a.match(L)||[];while(c=this[i++])if(e=qb(c),d=1===c.nodeType&&" "+pb(e)+" "){g=0;while(f=b[g++])d.indexOf(" "+f+" ")<0&&(d+=f+" ");h=pb(d),e!==h&&c.setAttribute("class",h)}}return this},removeClass:function(a){var b,c,d,e,f,g,h,i=0;if(r.isFunction(a))return this.each(function(b){r(this).removeClass(a.call(this,b,qb(this)))});if(!arguments.length)return this.attr("class","");if("string"==typeof a&&a){b=a.match(L)||[];while(c=this[i++])if(e=qb(c),d=1===c.nodeType&&" "+pb(e)+" "){g=0;while(f=b[g++])while(d.indexOf(" "+f+" ")>-1)d=d.replace(" "+f+" "," ");h=pb(d),e!==h&&c.setAttribute("class",h)}}return this},toggleClass:function(a,b){var c=typeof a;return"boolean"==typeof b&&"string"===c?b?this.addClass(a):this.removeClass(a):r.isFunction(a)?this.each(function(c){r(this).toggleClass(a.call(this,c,qb(this),b),b)}):this.each(function(){var b,d,e,f;if("string"===c){d=0,e=r(this),f=a.match(L)||[];while(b=f[d++])e.hasClass(b)?e.removeClass(b):e.addClass(b)}else void 0!==a&&"boolean"!==c||(b=qb(this),b&&W.set(this,"__className__",b),this.setAttribute&&this.setAttribute("class",b||a===!1?"":W.get(this,"__className__")||""))})},hasClass:function(a){var b,c,d=0;b=" "+a+" ";while(c=this[d++])if(1===c.nodeType&&(" "+pb(qb(c))+" ").indexOf(b)>-1)return!0;return!1}});var rb=/\r/g;r.fn.extend({val:function(a){var b,c,d,e=this[0];{if(arguments.length)return d=r.isFunction(a),this.each(function(c){var e;1===this.nodeType&&(e=d?a.call(this,c,r(this).val()):a,null==e?e="":"number"==typeof e?e+="":Array.isArray(e)&&(e=r.map(e,function(a){return null==a?"":a+""})),b=r.valHooks[this.type]||r.valHooks[this.nodeName.toLowerCase()],b&&"set"in b&&void 0!==b.set(this,e,"value")||(this.value=e))});if(e)return b=r.valHooks[e.type]||r.valHooks[e.nodeName.toLowerCase()],b&&"get"in b&&void 0!==(c=b.get(e,"value"))?c:(c=e.value,"string"==typeof c?c.replace(rb,""):null==c?"":c)}}}),r.extend({valHooks:{option:{get:function(a){var b=r.find.attr(a,"value");return null!=b?b:pb(r.text(a))}},select:{get:function(a){var b,c,d,e=a.options,f=a.selectedIndex,g="select-one"===a.type,h=g?null:[],i=g?f+1:e.length;for(d=f<0?i:g?f:0;d<i;d++)if(c=e[d],(c.selected||d===f)&&!c.disabled&&(!c.parentNode.disabled||!B(c.parentNode,"optgroup"))){if(b=r(c).val(),g)return b;h.push(b)}return h},set:function(a,b){var c,d,e=a.options,f=r.makeArray(b),g=e.length;while(g--)d=e[g],(d.selected=r.inArray(r.valHooks.option.get(d),f)>-1)&&(c=!0);return c||(a.selectedIndex=-1),f}}}}),r.each(["radio","checkbox"],function(){r.valHooks[this]={set:function(a,b){if(Array.isArray(b))return a.checked=r.inArray(r(a).val(),b)>-1}},o.checkOn||(r.valHooks[this].get=function(a){return null===a.getAttribute("value")?"on":a.value})});var sb=/^(?:focusinfocus|focusoutblur)$/;r.extend(r.event,{trigger:function(b,c,e,f){var g,h,i,j,k,m,n,o=[e||d],p=l.call(b,"type")?b.type:b,q=l.call(b,"namespace")?b.namespace.split("."):[];if(h=i=e=e||d,3!==e.nodeType&&8!==e.nodeType&&!sb.test(p+r.event.triggered)&&(p.indexOf(".")>-1&&(q=p.split("."),p=q.shift(),q.sort()),k=p.indexOf(":")<0&&"on"+p,b=b[r.expando]?b:new r.Event(p,"object"==typeof b&&b),b.isTrigger=f?2:3,b.namespace=q.join("."),b.rnamespace=b.namespace?new RegExp("(^|\\.)"+q.join("\\.(?:.*\\.|)")+"(\\.|$)"):null,b.result=void 0,b.target||(b.target=e),c=null==c?[b]:r.makeArray(c,[b]),n=r.event.special[p]||{},f||!n.trigger||n.trigger.apply(e,c)!==!1)){if(!f&&!n.noBubble&&!r.isWindow(e)){for(j=n.delegateType||p,sb.test(j+p)||(h=h.parentNode);h;h=h.parentNode)o.push(h),i=h;i===(e.ownerDocument||d)&&o.push(i.defaultView||i.parentWindow||a)}g=0;while((h=o[g++])&&!b.isPropagationStopped())b.type=g>1?j:n.bindType||p,m=(W.get(h,"events")||{})[b.type]&&W.get(h,"handle"),m&&m.apply(h,c),m=k&&h[k],m&&m.apply&&U(h)&&(b.result=m.apply(h,c),b.result===!1&&b.preventDefault());return b.type=p,f||b.isDefaultPrevented()||n._default&&n._default.apply(o.pop(),c)!==!1||!U(e)||k&&r.isFunction(e[p])&&!r.isWindow(e)&&(i=e[k],i&&(e[k]=null),r.event.triggered=p,e[p](),r.event.triggered=void 0,i&&(e[k]=i)),b.result}},simulate:function(a,b,c){var d=r.extend(new r.Event,c,{type:a,isSimulated:!0});r.event.trigger(d,null,b)}}),r.fn.extend({trigger:function(a,b){return this.each(function(){r.event.trigger(a,b,this)})},triggerHandler:function(a,b){var c=this[0];if(c)return r.event.trigger(a,b,c,!0)}}),r.each("blur focus focusin focusout resize scroll click dblclick mousedown mouseup mousemove mouseover mouseout mouseenter mouseleave change select submit keydown keypress keyup contextmenu".split(" "),function(a,b){r.fn[b]=function(a,c){return arguments.length>0?this.on(b,null,a,c):this.trigger(b)}}),r.fn.extend({hover:function(a,b){return this.mouseenter(a).mouseleave(b||a)}}),o.focusin="onfocusin"in a,o.focusin||r.each({focus:"focusin",blur:"focusout"},function(a,b){var c=function(a){r.event.simulate(b,a.target,r.event.fix(a))};r.event.special[b]={setup:function(){var d=this.ownerDocument||this,e=W.access(d,b);e||d.addEventListener(a,c,!0),W.access(d,b,(e||0)+1)},teardown:function(){var d=this.ownerDocument||this,e=W.access(d,b)-1;e?W.access(d,b,e):(d.removeEventListener(a,c,!0),W.remove(d,b))}}});var tb=a.location,ub=r.now(),vb=/\?/;r.parseXML=function(b){var c;if(!b||"string"!=typeof b)return null;try{c=(new a.DOMParser).parseFromString(b,"text/xml")}catch(d){c=void 0}return c&&!c.getElementsByTagName("parsererror").length||r.error("Invalid XML: "+b),c};var wb=/\[\]$/,xb=/\r?\n/g,yb=/^(?:submit|button|image|reset|file)$/i,zb=/^(?:input|select|textarea|keygen)/i;function Ab(a,b,c,d){var e;if(Array.isArray(b))r.each(b,function(b,e){c||wb.test(a)?d(a,e):Ab(a+"["+("object"==typeof e&&null!=e?b:"")+"]",e,c,d)});else if(c||"object"!==r.type(b))d(a,b);else for(e in b)Ab(a+"["+e+"]",b[e],c,d)}r.param=function(a,b){var c,d=[],e=function(a,b){var c=r.isFunction(b)?b():b;d[d.length]=encodeURIComponent(a)+"="+encodeURIComponent(null==c?"":c)};if(Array.isArray(a)||a.jquery&&!r.isPlainObject(a))r.each(a,function(){e(this.name,this.value)});else for(c in a)Ab(c,a[c],b,e);return d.join("&")},r.fn.extend({serialize:function(){return r.param(this.serializeArray())},serializeArray:function(){return this.map(function(){var a=r.prop(this,"elements");return a?r.makeArray(a):this}).filter(function(){var a=this.type;return this.name&&!r(this).is(":disabled")&&zb.test(this.nodeName)&&!yb.test(a)&&(this.checked||!ja.test(a))}).map(function(a,b){var c=r(this).val();return null==c?null:Array.isArray(c)?r.map(c,function(a){return{name:b.name,value:a.replace(xb,"\r\n")}}):{name:b.name,value:c.replace(xb,"\r\n")}}).get()}});var Bb=/%20/g,Cb=/#.*$/,Db=/([?&])_=[^&]*/,Eb=/^(.*?):[ \t]*([^\r\n]*)$/gm,Fb=/^(?:about|app|app-storage|.+-extension|file|res|widget):$/,Gb=/^(?:GET|HEAD)$/,Hb=/^\/\//,Ib={},Jb={},Kb="*/".concat("*"),Lb=d.createElement("a");Lb.href=tb.href;function Mb(a){return function(b,c){"string"!=typeof b&&(c=b,b="*");var d,e=0,f=b.toLowerCase().match(L)||[];if(r.isFunction(c))while(d=f[e++])"+"===d[0]?(d=d.slice(1)||"*",(a[d]=a[d]||[]).unshift(c)):(a[d]=a[d]||[]).push(c)}}function Nb(a,b,c,d){var e={},f=a===Jb;function g(h){var i;return e[h]=!0,r.each(a[h]||[],function(a,h){var j=h(b,c,d);return"string"!=typeof j||f||e[j]?f?!(i=j):void 0:(b.dataTypes.unshift(j),g(j),!1)}),i}return g(b.dataTypes[0])||!e["*"]&&g("*")}function Ob(a,b){var c,d,e=r.ajaxSettings.flatOptions||{};for(c in b)void 0!==b[c]&&((e[c]?a:d||(d={}))[c]=b[c]);return d&&r.extend(!0,a,d),a}function Pb(a,b,c){var d,e,f,g,h=a.contents,i=a.dataTypes;while("*"===i[0])i.shift(),void 0===d&&(d=a.mimeType||b.getResponseHeader("Content-Type"));if(d)for(e in h)if(h[e]&&h[e].test(d)){i.unshift(e);break}if(i[0]in c)f=i[0];else{for(e in c){if(!i[0]||a.converters[e+" "+i[0]]){f=e;break}g||(g=e)}f=f||g}if(f)return f!==i[0]&&i.unshift(f),c[f]}function Qb(a,b,c,d){var e,f,g,h,i,j={},k=a.dataTypes.slice();if(k[1])for(g in a.converters)j[g.toLowerCase()]=a.converters[g];f=k.shift();while(f)if(a.responseFields[f]&&(c[a.responseFields[f]]=b),!i&&d&&a.dataFilter&&(b=a.dataFilter(b,a.dataType)),i=f,f=k.shift())if("*"===f)f=i;else if("*"!==i&&i!==f){if(g=j[i+" "+f]||j["* "+f],!g)for(e in j)if(h=e.split(" "),h[1]===f&&(g=j[i+" "+h[0]]||j["* "+h[0]])){g===!0?g=j[e]:j[e]!==!0&&(f=h[0],k.unshift(h[1]));break}if(g!==!0)if(g&&a["throws"])b=g(b);else try{b=g(b)}catch(l){return{state:"parsererror",error:g?l:"No conversion from "+i+" to "+f}}}return{state:"success",data:b}}r.extend({active:0,lastModified:{},etag:{},ajaxSettings:{url:tb.href,type:"GET",isLocal:Fb.test(tb.protocol),global:!0,processData:!0,async:!0,contentType:"application/x-www-form-urlencoded; charset=UTF-8",accepts:{"*":Kb,text:"text/plain",html:"text/html",xml:"application/xml, text/xml",json:"application/json, text/javascript"},contents:{xml:/\bxml\b/,html:/\bhtml/,json:/\bjson\b/},responseFields:{xml:"responseXML",text:"responseText",json:"responseJSON"},converters:{"* text":String,"text html":!0,"text json":JSON.parse,"text xml":r.parseXML},flatOptions:{url:!0,context:!0}},ajaxSetup:function(a,b){return b?Ob(Ob(a,r.ajaxSettings),b):Ob(r.ajaxSettings,a)},ajaxPrefilter:Mb(Ib),ajaxTransport:Mb(Jb),ajax:function(b,c){"object"==typeof b&&(c=b,b=void 0),c=c||{};var e,f,g,h,i,j,k,l,m,n,o=r.ajaxSetup({},c),p=o.context||o,q=o.context&&(p.nodeType||p.jquery)?r(p):r.event,s=r.Deferred(),t=r.Callbacks("once memory"),u=o.statusCode||{},v={},w={},x="canceled",y={readyState:0,getResponseHeader:function(a){var b;if(k){if(!h){h={};while(b=Eb.exec(g))h[b[1].toLowerCase()]=b[2]}b=h[a.toLowerCase()]}return null==b?null:b},getAllResponseHeaders:function(){return k?g:null},setRequestHeader:function(a,b){return null==k&&(a=w[a.toLowerCase()]=w[a.toLowerCase()]||a,v[a]=b),this},overrideMimeType:function(a){return null==k&&(o.mimeType=a),this},statusCode:function(a){var b;if(a)if(k)y.always(a[y.status]);else for(b in a)u[b]=[u[b],a[b]];return this},abort:function(a){var b=a||x;return e&&e.abort(b),A(0,b),this}};if(s.promise(y),o.url=((b||o.url||tb.href)+"").replace(Hb,tb.protocol+"//"),o.type=c.method||c.type||o.method||o.type,o.dataTypes=(o.dataType||"*").toLowerCase().match(L)||[""],null==o.crossDomain){j=d.createElement("a");try{j.href=o.url,j.href=j.href,o.crossDomain=Lb.protocol+"//"+Lb.host!=j.protocol+"//"+j.host}catch(z){o.crossDomain=!0}}if(o.data&&o.processData&&"string"!=typeof o.data&&(o.data=r.param(o.data,o.traditional)),Nb(Ib,o,c,y),k)return y;l=r.event&&o.global,l&&0===r.active++&&r.event.trigger("ajaxStart"),o.type=o.type.toUpperCase(),o.hasContent=!Gb.test(o.type),f=o.url.replace(Cb,""),o.hasContent?o.data&&o.processData&&0===(o.contentType||"").indexOf("application/x-www-form-urlencoded")&&(o.data=o.data.replace(Bb,"+")):(n=o.url.slice(f.length),o.data&&(f+=(vb.test(f)?"&":"?")+o.data,delete o.data),o.cache===!1&&(f=f.replace(Db,"$1"),n=(vb.test(f)?"&":"?")+"_="+ub++ +n),o.url=f+n),o.ifModified&&(r.lastModified[f]&&y.setRequestHeader("If-Modified-Since",r.lastModified[f]),r.etag[f]&&y.setRequestHeader("If-None-Match",r.etag[f])),(o.data&&o.hasContent&&o.contentType!==!1||c.contentType)&&y.setRequestHeader("Content-Type",o.contentType),y.setRequestHeader("Accept",o.dataTypes[0]&&o.accepts[o.dataTypes[0]]?o.accepts[o.dataTypes[0]]+("*"!==o.dataTypes[0]?", "+Kb+"; q=0.01":""):o.accepts["*"]);for(m in o.headers)y.setRequestHeader(m,o.headers[m]);if(o.beforeSend&&(o.beforeSend.call(p,y,o)===!1||k))return y.abort();if(x="abort",t.add(o.complete),y.done(o.success),y.fail(o.error),e=Nb(Jb,o,c,y)){if(y.readyState=1,l&&q.trigger("ajaxSend",[y,o]),k)return y;o.async&&o.timeout>0&&(i=a.setTimeout(function(){y.abort("timeout")},o.timeout));try{k=!1,e.send(v,A)}catch(z){if(k)throw z;A(-1,z)}}else A(-1,"No Transport");function A(b,c,d,h){var j,m,n,v,w,x=c;k||(k=!0,i&&a.clearTimeout(i),e=void 0,g=h||"",y.readyState=b>0?4:0,j=b>=200&&b<300||304===b,d&&(v=Pb(o,y,d)),v=Qb(o,v,y,j),j?(o.ifModified&&(w=y.getResponseHeader("Last-Modified"),w&&(r.lastModified[f]=w),w=y.getResponseHeader("etag"),w&&(r.etag[f]=w)),204===b||"HEAD"===o.type?x="nocontent":304===b?x="notmodified":(x=v.state,m=v.data,n=v.error,j=!n)):(n=x,!b&&x||(x="error",b<0&&(b=0))),y.status=b,y.statusText=(c||x)+"",j?s.resolveWith(p,[m,x,y]):s.rejectWith(p,[y,x,n]),y.statusCode(u),u=void 0,l&&q.trigger(j?"ajaxSuccess":"ajaxError",[y,o,j?m:n]),t.fireWith(p,[y,x]),l&&(q.trigger("ajaxComplete",[y,o]),--r.active||r.event.trigger("ajaxStop")))}return y},getJSON:function(a,b,c){return r.get(a,b,c,"json")},getScript:function(a,b){return r.get(a,void 0,b,"script")}}),r.each(["get","post"],function(a,b){r[b]=function(a,c,d,e){return r.isFunction(c)&&(e=e||d,d=c,c=void 0),r.ajax(r.extend({url:a,type:b,dataType:e,data:c,success:d},r.isPlainObject(a)&&a))}}),r._evalUrl=function(a){return r.ajax({url:a,type:"GET",dataType:"script",cache:!0,async:!1,global:!1,"throws":!0})},r.fn.extend({wrapAll:function(a){var b;return this[0]&&(r.isFunction(a)&&(a=a.call(this[0])),b=r(a,this[0].ownerDocument).eq(0).clone(!0),this[0].parentNode&&b.insertBefore(this[0]),b.map(function(){var a=this;while(a.firstElementChild)a=a.firstElementChild;return a}).append(this)),this},wrapInner:function(a){return r.isFunction(a)?this.each(function(b){r(this).wrapInner(a.call(this,b))}):this.each(function(){var b=r(this),c=b.contents();c.length?c.wrapAll(a):b.append(a)})},wrap:function(a){var b=r.isFunction(a);return this.each(function(c){r(this).wrapAll(b?a.call(this,c):a)})},unwrap:function(a){return this.parent(a).not("body").each(function(){r(this).replaceWith(this.childNodes)}),this}}),r.expr.pseudos.hidden=function(a){return!r.expr.pseudos.visible(a)},r.expr.pseudos.visible=function(a){return!!(a.offsetWidth||a.offsetHeight||a.getClientRects().length)},r.ajaxSettings.xhr=function(){try{return new a.XMLHttpRequest}catch(b){}};var Rb={0:200,1223:204},Sb=r.ajaxSettings.xhr();o.cors=!!Sb&&"withCredentials"in Sb,o.ajax=Sb=!!Sb,r.ajaxTransport(function(b){var c,d;if(o.cors||Sb&&!b.crossDomain)return{send:function(e,f){var g,h=b.xhr();if(h.open(b.type,b.url,b.async,b.username,b.password),b.xhrFields)for(g in b.xhrFields)h[g]=b.xhrFields[g];b.mimeType&&h.overrideMimeType&&h.overrideMimeType(b.mimeType),b.crossDomain||e["X-Requested-With"]||(e["X-Requested-With"]="XMLHttpRequest");for(g in e)h.setRequestHeader(g,e[g]);c=function(a){return function(){c&&(c=d=h.onload=h.onerror=h.onabort=h.onreadystatechange=null,"abort"===a?h.abort():"error"===a?"number"!=typeof h.status?f(0,"error"):f(h.status,h.statusText):f(Rb[h.status]||h.status,h.statusText,"text"!==(h.responseType||"text")||"string"!=typeof h.responseText?{binary:h.response}:{text:h.responseText},h.getAllResponseHeaders()))}},h.onload=c(),d=h.onerror=c("error"),void 0!==h.onabort?h.onabort=d:h.onreadystatechange=function(){4===h.readyState&&a.setTimeout(function(){c&&d()})},c=c("abort");try{h.send(b.hasContent&&b.data||null)}catch(i){if(c)throw i}},abort:function(){c&&c()}}}),r.ajaxPrefilter(function(a){a.crossDomain&&(a.contents.script=!1)}),r.ajaxSetup({accepts:{script:"text/javascript, application/javascript, application/ecmascript, application/x-ecmascript"},contents:{script:/\b(?:java|ecma)script\b/},converters:{"text script":function(a){return r.globalEval(a),a}}}),r.ajaxPrefilter("script",function(a){void 0===a.cache&&(a.cache=!1),a.crossDomain&&(a.type="GET")}),r.ajaxTransport("script",function(a){if(a.crossDomain){var b,c;return{send:function(e,f){b=r("<script>").prop({charset:a.scriptCharset,src:a.url}).on("load error",c=function(a){b.remove(),c=null,a&&f("error"===a.type?404:200,a.type)}),d.head.appendChild(b[0])},abort:function(){c&&c()}}}});var Tb=[],Ub=/(=)\?(?=&|$)|\?\?/;r.ajaxSetup({jsonp:"callback",jsonpCallback:function(){var a=Tb.pop()||r.expando+"_"+ub++;return this[a]=!0,a}}),r.ajaxPrefilter("json jsonp",function(b,c,d){var e,f,g,h=b.jsonp!==!1&&(Ub.test(b.url)?"url":"string"==typeof b.data&&0===(b.contentType||"").indexOf("application/x-www-form-urlencoded")&&Ub.test(b.data)&&"data");if(h||"jsonp"===b.dataTypes[0])return e=b.jsonpCallback=r.isFunction(b.jsonpCallback)?b.jsonpCallback():b.jsonpCallback,h?b[h]=b[h].replace(Ub,"$1"+e):b.jsonp!==!1&&(b.url+=(vb.test(b.url)?"&":"?")+b.jsonp+"="+e),b.converters["script json"]=function(){return g||r.error(e+" was not called"),g[0]},b.dataTypes[0]="json",f=a[e],a[e]=function(){g=arguments},d.always(function(){void 0===f?r(a).removeProp(e):a[e]=f,b[e]&&(b.jsonpCallback=c.jsonpCallback,Tb.push(e)),g&&r.isFunction(f)&&f(g[0]),g=f=void 0}),"script"}),o.createHTMLDocument=function(){var a=d.implementation.createHTMLDocument("").body;return a.innerHTML="<form></form><form></form>",2===a.childNodes.length}(),r.parseHTML=function(a,b,c){if("string"!=typeof a)return[];"boolean"==typeof b&&(c=b,b=!1);var e,f,g;return b||(o.createHTMLDocument?(b=d.implementation.createHTMLDocument(""),e=b.createElement("base"),e.href=d.location.href,b.head.appendChild(e)):b=d),f=C.exec(a),g=!c&&[],f?[b.createElement(f[1])]:(f=qa([a],b,g),g&&g.length&&r(g).remove(),r.merge([],f.childNodes))},r.fn.load=function(a,b,c){var d,e,f,g=this,h=a.indexOf(" ");return h>-1&&(d=pb(a.slice(h)),a=a.slice(0,h)),r.isFunction(b)?(c=b,b=void 0):b&&"object"==typeof b&&(e="POST"),g.length>0&&r.ajax({url:a,type:e||"GET",dataType:"html",data:b}).done(function(a){f=arguments,g.html(d?r("<div>").append(r.parseHTML(a)).find(d):a)}).always(c&&function(a,b){g.each(function(){c.apply(this,f||[a.responseText,b,a])})}),this},r.each(["ajaxStart","ajaxStop","ajaxComplete","ajaxError","ajaxSuccess","ajaxSend"],function(a,b){r.fn[b]=function(a){return this.on(b,a)}}),r.expr.pseudos.animated=function(a){return r.grep(r.timers,function(b){return a===b.elem}).length},r.offset={setOffset:function(a,b,c){var d,e,f,g,h,i,j,k=r.css(a,"position"),l=r(a),m={};"static"===k&&(a.style.position="relative"),h=l.offset(),f=r.css(a,"top"),i=r.css(a,"left"),j=("absolute"===k||"fixed"===k)&&(f+i).indexOf("auto")>-1,j?(d=l.position(),g=d.top,e=d.left):(g=parseFloat(f)||0,e=parseFloat(i)||0),r.isFunction(b)&&(b=b.call(a,c,r.extend({},h))),null!=b.top&&(m.top=b.top-h.top+g),null!=b.left&&(m.left=b.left-h.left+e),"using"in b?b.using.call(a,m):l.css(m)}},r.fn.extend({offset:function(a){if(arguments.length)return void 0===a?this:this.each(function(b){r.offset.setOffset(this,a,b)});var b,c,d,e,f=this[0];if(f)return f.getClientRects().length?(d=f.getBoundingClientRect(),b=f.ownerDocument,c=b.documentElement,e=b.defaultView,{top:d.top+e.pageYOffset-c.clientTop,left:d.left+e.pageXOffset-c.clientLeft}):{top:0,left:0}},position:function(){if(this[0]){var a,b,c=this[0],d={top:0,left:0};return"fixed"===r.css(c,"position")?b=c.getBoundingClientRect():(a=this.offsetParent(),b=this.offset(),B(a[0],"html")||(d=a.offset()),d={top:d.top+r.css(a[0],"borderTopWidth",!0),left:d.left+r.css(a[0],"borderLeftWidth",!0)}),{top:b.top-d.top-r.css(c,"marginTop",!0),left:b.left-d.left-r.css(c,"marginLeft",!0)}}},offsetParent:function(){return this.map(function(){var a=this.offsetParent;while(a&&"static"===r.css(a,"position"))a=a.offsetParent;return a||ra})}}),r.each({scrollLeft:"pageXOffset",scrollTop:"pageYOffset"},function(a,b){var c="pageYOffset"===b;r.fn[a]=function(d){return T(this,function(a,d,e){var f;return r.isWindow(a)?f=a:9===a.nodeType&&(f=a.defaultView),void 0===e?f?f[b]:a[d]:void(f?f.scrollTo(c?f.pageXOffset:e,c?e:f.pageYOffset):a[d]=e)},a,d,arguments.length)}}),r.each(["top","left"],function(a,b){r.cssHooks[b]=Pa(o.pixelPosition,function(a,c){if(c)return c=Oa(a,b),Ma.test(c)?r(a).position()[b]+"px":c})}),r.each({Height:"height",Width:"width"},function(a,b){r.each({padding:"inner"+a,content:b,"":"outer"+a},function(c,d){r.fn[d]=function(e,f){var g=arguments.length&&(c||"boolean"!=typeof e),h=c||(e===!0||f===!0?"margin":"border");return T(this,function(b,c,e){var f;return r.isWindow(b)?0===d.indexOf("outer")?b["inner"+a]:b.document.documentElement["client"+a]:9===b.nodeType?(f=b.documentElement,Math.max(b.body["scroll"+a],f["scroll"+a],b.body["offset"+a],f["offset"+a],f["client"+a])):void 0===e?r.css(b,c,h):r.style(b,c,e,h)},b,g?e:void 0,g)}})}),r.fn.extend({bind:function(a,b,c){return this.on(a,null,b,c)},unbind:function(a,b){return this.off(a,null,b)},delegate:function(a,b,c,d){return this.on(b,a,c,d)},undelegate:function(a,b,c){return 1===arguments.length?this.off(a,"**"):this.off(b,a||"**",c)}}),r.holdReady=function(a){a?r.readyWait++:r.ready(!0)},r.isArray=Array.isArray,r.parseJSON=JSON.parse,r.nodeName=B,"function"==typeof define&&define.amd&&define("jquery",[],function(){return r});var Vb=a.jQuery,Wb=a.$;return r.noConflict=function(b){return a.$===r&&(a.$=Wb),b&&a.jQuery===r&&(a.jQuery=Vb),r},b||(a.jQuery=a.$=r),r});

					/* jQuery Floating Scrollbar - v0.4 - 02/28/2011 */
					  (function ($) { var win = $(this), html = $('html'), elems = $([]), current, previous, scroller = $('<div id="floating-scrollbar"><div/></div>'), scrollerInner = scroller.children(); scroller.hide().css({ position: 'fixed', bottom: 0, height: '30px', overflowX: 'auto', overflowY: 'hidden' }).scroll(function () { current && current.scrollLeft(scroller.scrollLeft()) }); scrollerInner.css({ border: '1px solid #fff', opacity: 0.01 }); $.fn.floatingScrollbar = function (state) { if (state === false) { elems = elems.not(this); this.unbind('scroll', scrollCurrent); if (!elems.length) { scroller.detach(); win.unbind('resize scroll', update) } } else if (this.length) { if (!elems.length) { win.resize(update).scroll(update) } elems = elems.add(this) } update(); return this }; $.floatingScrollbarUpdate = update; function setState(state) { scroller.toggle(!!state) } function scrollCurrent() { current && scroller.scrollLeft(current.scrollLeft()) } function update() { previous = current; current = null; elems.each(function () { var elem = $(this), top = elem.offset().top, bottom = top + elem.height(), viewportBottom = win.scrollTop() + win.height(), topOffset = 30; if (top + topOffset < viewportBottom && bottom > viewportBottom) { current = elem; return false } }); if (!current) { setState(); return } var scroll = current.scrollLeft(), scrollMax = current.scrollLeft(90019001).scrollLeft(), widthOuter = current.innerWidth(), widthInner = widthOuter + scrollMax; current.scrollLeft(scroll); if (widthInner <= widthOuter) { setState(); return } setState(true); if (!previous || previous[0] !== current[0]) { previous && previous.unbind('scroll', scrollCurrent); current.scroll(scrollCurrent).after(scroller) } scroller.css({ left: current.offset().left - win.scrollLeft(), width: widthOuter }).scrollLeft(scroll); scrollerInner.width(widthInner) } })(jQuery); $(function () { $('.sh .highlight, .sample').floatingScrollbar() })


/* For removig HTML characters from XML */
Decode=function(e){/*! https://mths.be/he v1.2.0 by @mathias | MIT license */ var c="object"==typeof exports&&exports,f="object"==typeof module&&module&&module.exports==c&&module,a="object"==typeof global&&global;(a.global===a||a.window===a)&&(e=a);var i=/&#(?:[xX][^a-fA-F0-9]|[^0-9xX])/,j=/&(CounterClockwiseContourIntegral|DoubleLongLeftRightArrow|ClockwiseContourIntegral|NotNestedGreaterGreater|NotSquareSupersetEqual|DiacriticalDoubleAcute|NotRightTriangleEqual|NotSucceedsSlantEqual|NotPrecedesSlantEqual|CloseCurlyDoubleQuote|NegativeVeryThinSpace|DoubleContourIntegral|FilledVerySmallSquare|CapitalDifferentialD|OpenCurlyDoubleQuote|EmptyVerySmallSquare|NestedGreaterGreater|DoubleLongRightArrow|NotLeftTriangleEqual|NotGreaterSlantEqual|ReverseUpEquilibrium|DoubleLeftRightArrow|NotSquareSubsetEqual|NotDoubleVerticalBar|RightArrowLeftArrow|NotGreaterFullEqual|NotRightTriangleBar|SquareSupersetEqual|DownLeftRightVector|DoubleLongLeftArrow|leftrightsquigarrow|LeftArrowRightArrow|NegativeMediumSpace|blacktriangleright|RightDownVectorBar|PrecedesSlantEqual|RightDoubleBracket|SucceedsSlantEqual|NotLeftTriangleBar|RightTriangleEqual|SquareIntersection|RightDownTeeVector|ReverseEquilibrium|NegativeThickSpace|longleftrightarrow|Longleftrightarrow|LongLeftRightArrow|DownRightTeeVector|DownRightVectorBar|GreaterSlantEqual|SquareSubsetEqual|LeftDownVectorBar|LeftDoubleBracket|VerticalSeparator|rightleftharpoons|NotGreaterGreater|NotSquareSuperset|blacktriangleleft|blacktriangledown|NegativeThinSpace|LeftDownTeeVector|NotLessSlantEqual|leftrightharpoons|DoubleUpDownArrow|DoubleVerticalBar|LeftTriangleEqual|FilledSmallSquare|twoheadrightarrow|NotNestedLessLess|DownLeftTeeVector|DownLeftVectorBar|RightAngleBracket|NotTildeFullEqual|NotReverseElement|RightUpDownVector|DiacriticalTilde|NotSucceedsTilde|circlearrowright|NotPrecedesEqual|rightharpoondown|DoubleRightArrow|NotSucceedsEqual|NonBreakingSpace|NotRightTriangle|LessEqualGreater|RightUpTeeVector|LeftAngleBracket|GreaterFullEqual|DownArrowUpArrow|RightUpVectorBar|twoheadleftarrow|GreaterEqualLess|downharpoonright|RightTriangleBar|ntrianglerighteq|NotSupersetEqual|LeftUpDownVector|DiacriticalAcute|rightrightarrows|vartriangleright|UpArrowDownArrow|DiacriticalGrave|UnderParenthesis|EmptySmallSquare|LeftUpVectorBar|leftrightarrows|DownRightVector|downharpoonleft|trianglerighteq|ShortRightArrow|OverParenthesis|DoubleLeftArrow|DoubleDownArrow|NotSquareSubset|bigtriangledown|ntrianglelefteq|UpperRightArrow|curvearrowright|vartriangleleft|NotLeftTriangle|nleftrightarrow|LowerRightArrow|NotHumpDownHump|NotGreaterTilde|rightthreetimes|LeftUpTeeVector|NotGreaterEqual|straightepsilon|LeftTriangleBar|rightsquigarrow|ContourIntegral|rightleftarrows|CloseCurlyQuote|RightDownVector|LeftRightVector|nLeftrightarrow|leftharpoondown|circlearrowleft|SquareSuperset|OpenCurlyQuote|hookrightarrow|HorizontalLine|DiacriticalDot|NotLessGreater|ntriangleright|DoubleRightTee|InvisibleComma|InvisibleTimes|LowerLeftArrow|DownLeftVector|NotSubsetEqual|curvearrowleft|trianglelefteq|NotVerticalBar|TildeFullEqual|downdownarrows|NotGreaterLess|RightTeeVector|ZeroWidthSpace|looparrowright|LongRightArrow|doublebarwedge|ShortLeftArrow|ShortDownArrow|RightVectorBar|GreaterGreater|ReverseElement|rightharpoonup|LessSlantEqual|leftthreetimes|upharpoonright|rightarrowtail|LeftDownVector|Longrightarrow|NestedLessLess|UpperLeftArrow|nshortparallel|leftleftarrows|leftrightarrow|Leftrightarrow|LeftRightArrow|longrightarrow|upharpoonleft|RightArrowBar|ApplyFunction|LeftTeeVector|leftarrowtail|NotEqualTilde|varsubsetneqq|varsupsetneqq|RightTeeArrow|SucceedsEqual|SucceedsTilde|LeftVectorBar|SupersetEqual|hookleftarrow|DifferentialD|VerticalTilde|VeryThinSpace|blacktriangle|bigtriangleup|LessFullEqual|divideontimes|leftharpoonup|UpEquilibrium|ntriangleleft|RightTriangle|measuredangle|shortparallel|longleftarrow|Longleftarrow|LongLeftArrow|DoubleLeftTee|Poincareplane|PrecedesEqual|triangleright|DoubleUpArrow|RightUpVector|fallingdotseq|looparrowleft|PrecedesTilde|NotTildeEqual|NotTildeTilde|smallsetminus|Proportional|triangleleft|triangledown|UnderBracket|NotHumpEqual|exponentiale|ExponentialE|NotLessTilde|HilbertSpace|RightCeiling|blacklozenge|varsupsetneq|HumpDownHump|GreaterEqual|VerticalLine|LeftTeeArrow|NotLessEqual|DownTeeArrow|LeftTriangle|varsubsetneq|Intersection|NotCongruent|DownArrowBar|LeftUpVector|LeftArrowBar|risingdotseq|GreaterTilde|RoundImplies|SquareSubset|ShortUpArrow|NotSuperset|quaternions|precnapprox|backepsilon|preccurlyeq|OverBracket|blacksquare|MediumSpace|VerticalBar|circledcirc|circleddash|CircleMinus|CircleTimes|LessGreater|curlyeqprec|curlyeqsucc|diamondsuit|UpDownArrow|Updownarrow|RuleDelayed|Rrightarrow|updownarrow|RightVector|nRightarrow|nrightarrow|eqslantless|LeftCeiling|Equilibrium|SmallCircle|expectation|NotSucceeds|thickapprox|GreaterLess|SquareUnion|NotPrecedes|NotLessLess|straightphi|succnapprox|succcurlyeq|SubsetEqual|sqsupseteq|Proportion|Laplacetrf|ImaginaryI|supsetneqq|NotGreater|gtreqqless|NotElement|ThickSpace|TildeEqual|TildeTilde|Fouriertrf|rmoustache|EqualTilde|eqslantgtr|UnderBrace|LeftVector|UpArrowBar|nLeftarrow|nsubseteqq|subsetneqq|nsupseteqq|nleftarrow|succapprox|lessapprox|UpTeeArrow|upuparrows|curlywedge|lesseqqgtr|varepsilon|varnothing|RightFloor|complement|CirclePlus|sqsubseteq|Lleftarrow|circledast|RightArrow|Rightarrow|rightarrow|lmoustache|Bernoullis|precapprox|mapstoleft|mapstodown|longmapsto|dotsquare|downarrow|DoubleDot|nsubseteq|supsetneq|leftarrow|nsupseteq|subsetneq|ThinSpace|ngeqslant|subseteqq|HumpEqual|NotSubset|triangleq|NotCupCap|lesseqgtr|heartsuit|TripleDot|Leftarrow|Coproduct|Congruent|varpropto|complexes|gvertneqq|LeftArrow|LessTilde|supseteqq|MinusPlus|CircleDot|nleqslant|NotExists|gtreqless|nparallel|UnionPlus|LeftFloor|checkmark|CenterDot|centerdot|Mellintrf|gtrapprox|bigotimes|OverBrace|spadesuit|therefore|pitchfork|rationals|PlusMinus|Backslash|Therefore|DownBreve|backsimeq|backprime|DownArrow|nshortmid|Downarrow|lvertneqq|eqvparsl|imagline|imagpart|infintie|integers|Integral|intercal|LessLess|Uarrocir|intlarhk|sqsupset|angmsdaf|sqsubset|llcorner|vartheta|cupbrcap|lnapprox|Superset|SuchThat|succnsim|succneqq|angmsdag|biguplus|curlyvee|trpezium|Succeeds|NotTilde|bigwedge|angmsdah|angrtvbd|triminus|cwconint|fpartint|lrcorner|smeparsl|subseteq|urcorner|lurdshar|laemptyv|DDotrahd|approxeq|ldrushar|awconint|mapstoup|backcong|shortmid|triangle|geqslant|gesdotol|timesbar|circledR|circledS|setminus|multimap|naturals|scpolint|ncongdot|RightTee|boxminus|gnapprox|boxtimes|andslope|thicksim|angmsdaa|varsigma|cirfnint|rtriltri|angmsdab|rppolint|angmsdac|barwedge|drbkarow|clubsuit|thetasym|bsolhsub|capbrcup|dzigrarr|doteqdot|DotEqual|dotminus|UnderBar|NotEqual|realpart|otimesas|ulcorner|hksearow|hkswarow|parallel|PartialD|elinters|emptyset|plusacir|bbrktbrk|angmsdad|pointint|bigoplus|angmsdae|Precedes|bigsqcup|varkappa|notindot|supseteq|precneqq|precnsim|profalar|profline|profsurf|leqslant|lesdotor|raemptyv|subplus|notnivb|notnivc|subrarr|zigrarr|vzigzag|submult|subedot|Element|between|cirscir|larrbfs|larrsim|lotimes|lbrksld|lbrkslu|lozenge|ldrdhar|dbkarow|bigcirc|epsilon|simrarr|simplus|ltquest|Epsilon|luruhar|gtquest|maltese|npolint|eqcolon|npreceq|bigodot|ddagger|gtrless|bnequiv|harrcir|ddotseq|equivDD|backsim|demptyv|nsqsube|nsqsupe|Upsilon|nsubset|upsilon|minusdu|nsucceq|swarrow|nsupset|coloneq|searrow|boxplus|napprox|natural|asympeq|alefsym|congdot|nearrow|bigstar|diamond|supplus|tritime|LeftTee|nvinfin|triplus|NewLine|nvltrie|nvrtrie|nwarrow|nexists|Diamond|ruluhar|Implies|supmult|angzarr|suplarr|suphsub|questeq|because|digamma|Because|olcross|bemptyv|omicron|Omicron|rotimes|NoBreak|intprod|angrtvb|orderof|uwangle|suphsol|lesdoto|orslope|DownTee|realine|cudarrl|rdldhar|OverBar|supedot|lessdot|supdsub|topfork|succsim|rbrkslu|rbrksld|pertenk|cudarrr|isindot|planckh|lessgtr|pluscir|gesdoto|plussim|plustwo|lesssim|cularrp|rarrsim|Cayleys|notinva|notinvb|notinvc|UpArrow|Uparrow|uparrow|NotLess|dwangle|precsim|Product|curarrm|Cconint|dotplus|rarrbfs|ccupssm|Cedilla|cemptyv|notniva|quatint|frac35|frac38|frac45|frac56|frac58|frac78|tridot|xoplus|gacute|gammad|Gammad|lfisht|lfloor|bigcup|sqsupe|gbreve|Gbreve|lharul|sqsube|sqcups|Gcedil|apacir|llhard|lmidot|Lmidot|lmoust|andand|sqcaps|approx|Abreve|spades|circeq|tprime|divide|topcir|Assign|topbot|gesdot|divonx|xuplus|timesd|gesles|atilde|solbar|SOFTcy|loplus|timesb|lowast|lowbar|dlcorn|dlcrop|softcy|dollar|lparlt|thksim|lrhard|Atilde|lsaquo|smashp|bigvee|thinsp|wreath|bkarow|lsquor|lstrok|Lstrok|lthree|ltimes|ltlarr|DotDot|simdot|ltrPar|weierp|xsqcup|angmsd|sigmav|sigmaf|zeetrf|Zcaron|zcaron|mapsto|vsupne|thetav|cirmid|marker|mcomma|Zacute|vsubnE|there4|gtlPar|vsubne|bottom|gtrarr|SHCHcy|shchcy|midast|midcir|middot|minusb|minusd|gtrdot|bowtie|sfrown|mnplus|models|colone|seswar|Colone|mstpos|searhk|gtrsim|nacute|Nacute|boxbox|telrec|hairsp|Tcedil|nbumpe|scnsim|ncaron|Ncaron|ncedil|Ncedil|hamilt|Scedil|nearhk|hardcy|HARDcy|tcedil|Tcaron|commat|nequiv|nesear|tcaron|target|hearts|nexist|varrho|scedil|Scaron|scaron|hellip|Sacute|sacute|hercon|swnwar|compfn|rtimes|rthree|rsquor|rsaquo|zacute|wedgeq|homtht|barvee|barwed|Barwed|rpargt|horbar|conint|swarhk|roplus|nltrie|hslash|hstrok|Hstrok|rmoust|Conint|bprime|hybull|hyphen|iacute|Iacute|supsup|supsub|supsim|varphi|coprod|brvbar|agrave|Supset|supset|igrave|Igrave|notinE|Agrave|iiiint|iinfin|copysr|wedbar|Verbar|vangrt|becaus|incare|verbar|inodot|bullet|drcorn|intcal|drcrop|cularr|vellip|Utilde|bumpeq|cupcap|dstrok|Dstrok|CupCap|cupcup|cupdot|eacute|Eacute|supdot|iquest|easter|ecaron|Ecaron|ecolon|isinsv|utilde|itilde|Itilde|curarr|succeq|Bumpeq|cacute|ulcrop|nparsl|Cacute|nprcue|egrave|Egrave|nrarrc|nrarrw|subsup|subsub|nrtrie|jsercy|nsccue|Jsercy|kappav|kcedil|Kcedil|subsim|ulcorn|nsimeq|egsdot|veebar|kgreen|capand|elsdot|Subset|subset|curren|aacute|lacute|Lacute|emptyv|ntilde|Ntilde|lagran|lambda|Lambda|capcap|Ugrave|langle|subdot|emsp13|numero|emsp14|nvdash|nvDash|nVdash|nVDash|ugrave|ufisht|nvHarr|larrfs|nvlArr|larrhk|larrlp|larrpl|nvrArr|Udblac|nwarhk|larrtl|nwnear|oacute|Oacute|latail|lAtail|sstarf|lbrace|odblac|Odblac|lbrack|udblac|odsold|eparsl|lcaron|Lcaron|ograve|Ograve|lcedil|Lcedil|Aacute|ssmile|ssetmn|squarf|ldquor|capcup|ominus|cylcty|rharul|eqcirc|dagger|rfloor|rfisht|Dagger|daleth|equals|origof|capdot|equest|dcaron|Dcaron|rdquor|oslash|Oslash|otilde|Otilde|otimes|Otimes|urcrop|Ubreve|ubreve|Yacute|Uacute|uacute|Rcedil|rcedil|urcorn|parsim|Rcaron|Vdashl|rcaron|Tstrok|percnt|period|permil|Exists|yacute|rbrack|rbrace|phmmat|ccaron|Ccaron|planck|ccedil|plankv|tstrok|female|plusdo|plusdu|ffilig|plusmn|ffllig|Ccedil|rAtail|dfisht|bernou|ratail|Rarrtl|rarrtl|angsph|rarrpl|rarrlp|rarrhk|xwedge|xotime|forall|ForAll|Vvdash|vsupnE|preceq|bigcap|frac12|frac13|frac14|primes|rarrfs|prnsim|frac15|Square|frac16|square|lesdot|frac18|frac23|propto|prurel|rarrap|rangle|puncsp|frac25|Racute|qprime|racute|lesges|frac34|abreve|AElig|eqsim|utdot|setmn|urtri|Equal|Uring|seArr|uring|searr|dashv|Dashv|mumap|nabla|iogon|Iogon|sdote|sdotb|scsim|napid|napos|equiv|natur|Acirc|dblac|erarr|nbump|iprod|erDot|ucirc|awint|esdot|angrt|ncong|isinE|scnap|Scirc|scirc|ndash|isins|Ubrcy|nearr|neArr|isinv|nedot|ubrcy|acute|Ycirc|iukcy|Iukcy|xutri|nesim|caret|jcirc|Jcirc|caron|twixt|ddarr|sccue|exist|jmath|sbquo|ngeqq|angst|ccaps|lceil|ngsim|UpTee|delta|Delta|rtrif|nharr|nhArr|nhpar|rtrie|jukcy|Jukcy|kappa|rsquo|Kappa|nlarr|nlArr|TSHcy|rrarr|aogon|Aogon|fflig|xrarr|tshcy|ccirc|nleqq|filig|upsih|nless|dharl|nlsim|fjlig|ropar|nltri|dharr|robrk|roarr|fllig|fltns|roang|rnmid|subnE|subne|lAarr|trisb|Ccirc|acirc|ccups|blank|VDash|forkv|Vdash|langd|cedil|blk12|blk14|laquo|strns|diams|notin|vDash|larrb|blk34|block|disin|uplus|vdash|vBarv|aelig|starf|Wedge|check|xrArr|lates|lbarr|lBarr|notni|lbbrk|bcong|frasl|lbrke|frown|vrtri|vprop|vnsup|gamma|Gamma|wedge|xodot|bdquo|srarr|doteq|ldquo|boxdl|boxdL|gcirc|Gcirc|boxDl|boxDL|boxdr|boxdR|boxDr|TRADE|trade|rlhar|boxDR|vnsub|npart|vltri|rlarr|boxhd|boxhD|nprec|gescc|nrarr|nrArr|boxHd|boxHD|boxhu|boxhU|nrtri|boxHu|clubs|boxHU|times|colon|Colon|gimel|xlArr|Tilde|nsime|tilde|nsmid|nspar|THORN|thorn|xlarr|nsube|nsubE|thkap|xhArr|comma|nsucc|boxul|boxuL|nsupe|nsupE|gneqq|gnsim|boxUl|boxUL|grave|boxur|boxuR|boxUr|boxUR|lescc|angle|bepsi|boxvh|varpi|boxvH|numsp|Theta|gsime|gsiml|theta|boxVh|boxVH|boxvl|gtcir|gtdot|boxvL|boxVl|boxVL|crarr|cross|Cross|nvsim|boxvr|nwarr|nwArr|sqsup|dtdot|Uogon|lhard|lharu|dtrif|ocirc|Ocirc|lhblk|duarr|odash|sqsub|Hacek|sqcup|llarr|duhar|oelig|OElig|ofcir|boxvR|uogon|lltri|boxVr|csube|uuarr|ohbar|csupe|ctdot|olarr|olcir|harrw|oline|sqcap|omacr|Omacr|omega|Omega|boxVR|aleph|lneqq|lnsim|loang|loarr|rharu|lobrk|hcirc|operp|oplus|rhard|Hcirc|orarr|Union|order|ecirc|Ecirc|cuepr|szlig|cuesc|breve|reals|eDDot|Breve|hoarr|lopar|utrif|rdquo|Umacr|umacr|efDot|swArr|ultri|alpha|rceil|ovbar|swarr|Wcirc|wcirc|smtes|smile|bsemi|lrarr|aring|parsl|lrhar|bsime|uhblk|lrtri|cupor|Aring|uharr|uharl|slarr|rbrke|bsolb|lsime|rbbrk|RBarr|lsimg|phone|rBarr|rbarr|icirc|lsquo|Icirc|emacr|Emacr|ratio|simne|plusb|simlE|simgE|simeq|pluse|ltcir|ltdot|empty|xharr|xdtri|iexcl|Alpha|ltrie|rarrw|pound|ltrif|xcirc|bumpe|prcue|bumpE|asymp|amacr|cuvee|Sigma|sigma|iiint|udhar|iiota|ijlig|IJlig|supnE|imacr|Imacr|prime|Prime|image|prnap|eogon|Eogon|rarrc|mdash|mDDot|cuwed|imath|supne|imped|Amacr|udarr|prsim|micro|rarrb|cwint|raquo|infin|eplus|range|rangd|Ucirc|radic|minus|amalg|veeeq|rAarr|epsiv|ycirc|quest|sharp|quot|zwnj|Qscr|race|qscr|Qopf|qopf|qint|rang|Rang|Zscr|zscr|Zopf|zopf|rarr|rArr|Rarr|Pscr|pscr|prop|prod|prnE|prec|ZHcy|zhcy|prap|Zeta|zeta|Popf|popf|Zdot|plus|zdot|Yuml|yuml|phiv|YUcy|yucy|Yscr|yscr|perp|Yopf|yopf|part|para|YIcy|Ouml|rcub|yicy|YAcy|rdca|ouml|osol|Oscr|rdsh|yacy|real|oscr|xvee|andd|rect|andv|Xscr|oror|ordm|ordf|xscr|ange|aopf|Aopf|rHar|Xopf|opar|Oopf|xopf|xnis|rhov|oopf|omid|xmap|oint|apid|apos|ogon|ascr|Ascr|odot|odiv|xcup|xcap|ocir|oast|nvlt|nvle|nvgt|nvge|nvap|Wscr|wscr|auml|ntlg|ntgl|nsup|nsub|nsim|Nscr|nscr|nsce|Wopf|ring|npre|wopf|npar|Auml|Barv|bbrk|Nopf|nopf|nmid|nLtv|beta|ropf|Ropf|Beta|beth|nles|rpar|nleq|bnot|bNot|nldr|NJcy|rscr|Rscr|Vscr|vscr|rsqb|njcy|bopf|nisd|Bopf|rtri|Vopf|nGtv|ngtr|vopf|boxh|boxH|boxv|nges|ngeq|boxV|bscr|scap|Bscr|bsim|Vert|vert|bsol|bull|bump|caps|cdot|ncup|scnE|ncap|nbsp|napE|Cdot|cent|sdot|Vbar|nang|vBar|chcy|Mscr|mscr|sect|semi|CHcy|Mopf|mopf|sext|circ|cire|mldr|mlcp|cirE|comp|shcy|SHcy|vArr|varr|cong|copf|Copf|copy|COPY|malt|male|macr|lvnE|cscr|ltri|sime|ltcc|simg|Cscr|siml|csub|Uuml|lsqb|lsim|uuml|csup|Lscr|lscr|utri|smid|lpar|cups|smte|lozf|darr|Lopf|Uscr|solb|lopf|sopf|Sopf|lneq|uscr|spar|dArr|lnap|Darr|dash|Sqrt|LJcy|ljcy|lHar|dHar|Upsi|upsi|diam|lesg|djcy|DJcy|leqq|dopf|Dopf|dscr|Dscr|dscy|ldsh|ldca|squf|DScy|sscr|Sscr|dsol|lcub|late|star|Star|Uopf|Larr|lArr|larr|uopf|dtri|dzcy|sube|subE|Lang|lang|Kscr|kscr|Kopf|kopf|KJcy|kjcy|KHcy|khcy|DZcy|ecir|edot|eDot|Jscr|jscr|succ|Jopf|jopf|Edot|uHar|emsp|ensp|Iuml|iuml|eopf|isin|Iscr|iscr|Eopf|epar|sung|epsi|escr|sup1|sup2|sup3|Iota|iota|supe|supE|Iopf|iopf|IOcy|iocy|Escr|esim|Esim|imof|Uarr|QUOT|uArr|uarr|euml|IEcy|iecy|Idot|Euml|euro|excl|Hscr|hscr|Hopf|hopf|TScy|tscy|Tscr|hbar|tscr|flat|tbrk|fnof|hArr|harr|half|fopf|Fopf|tdot|gvnE|fork|trie|gtcc|fscr|Fscr|gdot|gsim|Gscr|gscr|Gopf|gopf|gneq|Gdot|tosa|gnap|Topf|topf|geqq|toea|GJcy|gjcy|tint|gesl|mid|Sfr|ggg|top|ges|gla|glE|glj|geq|gne|gEl|gel|gnE|Gcy|gcy|gap|Tfr|tfr|Tcy|tcy|Hat|Tau|Ffr|tau|Tab|hfr|Hfr|ffr|Fcy|fcy|icy|Icy|iff|ETH|eth|ifr|Ifr|Eta|eta|int|Int|Sup|sup|ucy|Ucy|Sum|sum|jcy|ENG|ufr|Ufr|eng|Jcy|jfr|els|ell|egs|Efr|efr|Jfr|uml|kcy|Kcy|Ecy|ecy|kfr|Kfr|lap|Sub|sub|lat|lcy|Lcy|leg|Dot|dot|lEg|leq|les|squ|div|die|lfr|Lfr|lgE|Dfr|dfr|Del|deg|Dcy|dcy|lne|lnE|sol|loz|smt|Cup|lrm|cup|lsh|Lsh|sim|shy|map|Map|mcy|Mcy|mfr|Mfr|mho|gfr|Gfr|sfr|cir|Chi|chi|nap|Cfr|vcy|Vcy|cfr|Scy|scy|ncy|Ncy|vee|Vee|Cap|cap|nfr|scE|sce|Nfr|nge|ngE|nGg|vfr|Vfr|ngt|bot|nGt|nis|niv|Rsh|rsh|nle|nlE|bne|Bfr|bfr|nLl|nlt|nLt|Bcy|bcy|not|Not|rlm|wfr|Wfr|npr|nsc|num|ocy|ast|Ocy|ofr|xfr|Xfr|Ofr|ogt|ohm|apE|olt|Rho|ape|rho|Rfr|rfr|ord|REG|ang|reg|orv|And|and|AMP|Rcy|amp|Afr|ycy|Ycy|yen|yfr|Yfr|rcy|par|pcy|Pcy|pfr|Pfr|phi|Phi|afr|Acy|acy|zcy|Zcy|piv|acE|acd|zfr|Zfr|pre|prE|psi|Psi|qfr|Qfr|zwj|Or|ge|Gg|gt|gg|el|oS|lt|Lt|LT|Re|lg|gl|eg|ne|Im|it|le|DD|wp|wr|nu|Nu|dd|lE|Sc|sc|pi|Pi|ee|af|ll|Ll|rx|gE|xi|pm|Xi|ic|pr|Pr|in|ni|mp|mu|ac|Mu|or|ap|Gt|GT|ii);|&(Aacute|Agrave|Atilde|Ccedil|Eacute|Egrave|Iacute|Igrave|Ntilde|Oacute|Ograve|Oslash|Otilde|Uacute|Ugrave|Yacute|aacute|agrave|atilde|brvbar|ccedil|curren|divide|eacute|egrave|frac12|frac14|frac34|iacute|igrave|iquest|middot|ntilde|oacute|ograve|oslash|otilde|plusmn|uacute|ugrave|yacute|AElig|Acirc|Aring|Ecirc|Icirc|Ocirc|THORN|Ucirc|acirc|acute|aelig|aring|cedil|ecirc|icirc|iexcl|laquo|micro|ocirc|pound|raquo|szlig|thorn|times|ucirc|Auml|COPY|Euml|Iuml|Ouml|QUOT|Uuml|auml|cent|copy|euml|iuml|macr|nbsp|ordf|ordm|ouml|para|quot|sect|sup1|sup2|sup3|uuml|yuml|AMP|ETH|REG|amp|deg|eth|not|reg|shy|uml|yen|GT|LT|gt|lt)(?!;)([=a-zA-Z0-9]?)|&#([0-9]+)(;?)|&#[xX]([a-fA-F0-9]+)(;?)|&([0-9a-zA-Z]+)/g,k={aacute:"\xe1",Aacute:"\xc1",abreve:"\u0103",Abreve:"\u0102",ac:"\u223E",acd:"\u223F",acE:"\u223E\u0333",acirc:"\xe2",Acirc:"\xc2",acute:"\xb4",acy:"\u0430",Acy:"\u0410",aelig:"\xe6",AElig:"\xc6",af:"\u2061",afr:"\uD835\uDD1E",Afr:"\uD835\uDD04",agrave:"\xe0",Agrave:"\xc0",alefsym:"\u2135",aleph:"\u2135",alpha:"\u03B1",Alpha:"\u0391",amacr:"\u0101",Amacr:"\u0100",amalg:"\u2A3F",amp:"&",AMP:"&",and:"\u2227",And:"\u2A53",andand:"\u2A55",andd:"\u2A5C",andslope:"\u2A58",andv:"\u2A5A",ang:"\u2220",ange:"\u29A4",angle:"\u2220",angmsd:"\u2221",angmsdaa:"\u29A8",angmsdab:"\u29A9",angmsdac:"\u29AA",angmsdad:"\u29AB",angmsdae:"\u29AC",angmsdaf:"\u29AD",angmsdag:"\u29AE",angmsdah:"\u29AF",angrt:"\u221F",angrtvb:"\u22BE",angrtvbd:"\u299D",angsph:"\u2222",angst:"\xc5",angzarr:"\u237C",aogon:"\u0105",Aogon:"\u0104",aopf:"\uD835\uDD52",Aopf:"\uD835\uDD38",ap:"\u2248",apacir:"\u2A6F",ape:"\u224A",apE:"\u2A70",apid:"\u224B",apos:"'",ApplyFunction:"\u2061",approx:"\u2248",approxeq:"\u224A",aring:"\xe5",Aring:"\xc5",ascr:"\uD835\uDCB6",Ascr:"\uD835\uDC9C",Assign:"\u2254",ast:"*",asymp:"\u2248",asympeq:"\u224D",atilde:"\xe3",Atilde:"\xc3",auml:"\xe4",Auml:"\xc4",awconint:"\u2233",awint:"\u2A11",backcong:"\u224C",backepsilon:"\u03F6",backprime:"\u2035",backsim:"\u223D",backsimeq:"\u22CD",Backslash:"\u2216",Barv:"\u2AE7",barvee:"\u22BD",barwed:"\u2305",Barwed:"\u2306",barwedge:"\u2305",bbrk:"\u23B5",bbrktbrk:"\u23B6",bcong:"\u224C",bcy:"\u0431",Bcy:"\u0411",bdquo:"\u201E",becaus:"\u2235",because:"\u2235",Because:"\u2235",bemptyv:"\u29B0",bepsi:"\u03F6",bernou:"\u212C",Bernoullis:"\u212C",beta:"\u03B2",Beta:"\u0392",beth:"\u2136",between:"\u226C",bfr:"\uD835\uDD1F",Bfr:"\uD835\uDD05",bigcap:"\u22C2",bigcirc:"\u25EF",bigcup:"\u22C3",bigodot:"\u2A00",bigoplus:"\u2A01",bigotimes:"\u2A02",bigsqcup:"\u2A06",bigstar:"\u2605",bigtriangledown:"\u25BD",bigtriangleup:"\u25B3",biguplus:"\u2A04",bigvee:"\u22C1",bigwedge:"\u22C0",bkarow:"\u290D",blacklozenge:"\u29EB",blacksquare:"\u25AA",blacktriangle:"\u25B4",blacktriangledown:"\u25BE",blacktriangleleft:"\u25C2",blacktriangleright:"\u25B8",blank:"\u2423",blk12:"\u2592",blk14:"\u2591",blk34:"\u2593",block:"\u2588",bne:"=\u20E5",bnequiv:"\u2261\u20E5",bnot:"\u2310",bNot:"\u2AED",bopf:"\uD835\uDD53",Bopf:"\uD835\uDD39",bot:"\u22A5",bottom:"\u22A5",bowtie:"\u22C8",boxbox:"\u29C9",boxdl:"\u2510",boxdL:"\u2555",boxDl:"\u2556",boxDL:"\u2557",boxdr:"\u250C",boxdR:"\u2552",boxDr:"\u2553",boxDR:"\u2554",boxh:"\u2500",boxH:"\u2550",boxhd:"\u252C",boxhD:"\u2565",boxHd:"\u2564",boxHD:"\u2566",boxhu:"\u2534",boxhU:"\u2568",boxHu:"\u2567",boxHU:"\u2569",boxminus:"\u229F",boxplus:"\u229E",boxtimes:"\u22A0",boxul:"\u2518",boxuL:"\u255B",boxUl:"\u255C",boxUL:"\u255D",boxur:"\u2514",boxuR:"\u2558",boxUr:"\u2559",boxUR:"\u255A",boxv:"\u2502",boxV:"\u2551",boxvh:"\u253C",boxvH:"\u256A",boxVh:"\u256B",boxVH:"\u256C",boxvl:"\u2524",boxvL:"\u2561",boxVl:"\u2562",boxVL:"\u2563",boxvr:"\u251C",boxvR:"\u255E",boxVr:"\u255F",boxVR:"\u2560",bprime:"\u2035",breve:"\u02D8",Breve:"\u02D8",brvbar:"\xa6",bscr:"\uD835\uDCB7",Bscr:"\u212C",bsemi:"\u204F",bsim:"\u223D",bsime:"\u22CD",bsol:"\\",bsolb:"\u29C5",bsolhsub:"\u27C8",bull:"\u2022",bullet:"\u2022",bump:"\u224E",bumpe:"\u224F",bumpE:"\u2AAE",bumpeq:"\u224F",Bumpeq:"\u224E",cacute:"\u0107",Cacute:"\u0106",cap:"\u2229",Cap:"\u22D2",capand:"\u2A44",capbrcup:"\u2A49",capcap:"\u2A4B",capcup:"\u2A47",capdot:"\u2A40",CapitalDifferentialD:"\u2145",caps:"\u2229\uFE00",caret:"\u2041",caron:"\u02C7",Cayleys:"\u212D",ccaps:"\u2A4D",ccaron:"\u010D",Ccaron:"\u010C",ccedil:"\xe7",Ccedil:"\xc7",ccirc:"\u0109",Ccirc:"\u0108",Cconint:"\u2230",ccups:"\u2A4C",ccupssm:"\u2A50",cdot:"\u010B",Cdot:"\u010A",cedil:"\xb8",Cedilla:"\xb8",cemptyv:"\u29B2",cent:"\xa2",centerdot:"\xb7",CenterDot:"\xb7",cfr:"\uD835\uDD20",Cfr:"\u212D",chcy:"\u0447",CHcy:"\u0427",check:"\u2713",checkmark:"\u2713",chi:"\u03C7",Chi:"\u03A7",cir:"\u25CB",circ:"\u02C6",circeq:"\u2257",circlearrowleft:"\u21BA",circlearrowright:"\u21BB",circledast:"\u229B",circledcirc:"\u229A",circleddash:"\u229D",CircleDot:"\u2299",circledR:"\xae",circledS:"\u24C8",CircleMinus:"\u2296",CirclePlus:"\u2295",CircleTimes:"\u2297",cire:"\u2257",cirE:"\u29C3",cirfnint:"\u2A10",cirmid:"\u2AEF",cirscir:"\u29C2",ClockwiseContourIntegral:"\u2232",CloseCurlyDoubleQuote:"\u201D",CloseCurlyQuote:"\u2019",clubs:"\u2663",clubsuit:"\u2663",colon:":",Colon:"\u2237",colone:"\u2254",Colone:"\u2A74",coloneq:"\u2254",comma:",",commat:"@",comp:"\u2201",compfn:"\u2218",complement:"\u2201",complexes:"\u2102",cong:"\u2245",congdot:"\u2A6D",Congruent:"\u2261",conint:"\u222E",Conint:"\u222F",ContourIntegral:"\u222E",copf:"\uD835\uDD54",Copf:"\u2102",coprod:"\u2210",Coproduct:"\u2210",copy:"\xa9",COPY:"\xa9",copysr:"\u2117",CounterClockwiseContourIntegral:"\u2233",crarr:"\u21B5",cross:"\u2717",Cross:"\u2A2F",cscr:"\uD835\uDCB8",Cscr:"\uD835\uDC9E",csub:"\u2ACF",csube:"\u2AD1",csup:"\u2AD0",csupe:"\u2AD2",ctdot:"\u22EF",cudarrl:"\u2938",cudarrr:"\u2935",cuepr:"\u22DE",cuesc:"\u22DF",cularr:"\u21B6",cularrp:"\u293D",cup:"\u222A",Cup:"\u22D3",cupbrcap:"\u2A48",cupcap:"\u2A46",CupCap:"\u224D",cupcup:"\u2A4A",cupdot:"\u228D",cupor:"\u2A45",cups:"\u222A\uFE00",curarr:"\u21B7",curarrm:"\u293C",curlyeqprec:"\u22DE",curlyeqsucc:"\u22DF",curlyvee:"\u22CE",curlywedge:"\u22CF",curren:"\xa4",curvearrowleft:"\u21B6",curvearrowright:"\u21B7",cuvee:"\u22CE",cuwed:"\u22CF",cwconint:"\u2232",cwint:"\u2231",cylcty:"\u232D",dagger:"\u2020",Dagger:"\u2021",daleth:"\u2138",darr:"\u2193",dArr:"\u21D3",Darr:"\u21A1",dash:"\u2010",dashv:"\u22A3",Dashv:"\u2AE4",dbkarow:"\u290F",dblac:"\u02DD",dcaron:"\u010F",Dcaron:"\u010E",dcy:"\u0434",Dcy:"\u0414",dd:"\u2146",DD:"\u2145",ddagger:"\u2021",ddarr:"\u21CA",DDotrahd:"\u2911",ddotseq:"\u2A77",deg:"\xb0",Del:"\u2207",delta:"\u03B4",Delta:"\u0394",demptyv:"\u29B1",dfisht:"\u297F",dfr:"\uD835\uDD21",Dfr:"\uD835\uDD07",dHar:"\u2965",dharl:"\u21C3",dharr:"\u21C2",DiacriticalAcute:"\xb4",DiacriticalDot:"\u02D9",DiacriticalDoubleAcute:"\u02DD",DiacriticalGrave:"`",DiacriticalTilde:"\u02DC",diam:"\u22C4",diamond:"\u22C4",Diamond:"\u22C4",diamondsuit:"\u2666",diams:"\u2666",die:"\xa8",DifferentialD:"\u2146",digamma:"\u03DD",disin:"\u22F2",div:"\xf7",divide:"\xf7",divideontimes:"\u22C7",divonx:"\u22C7",djcy:"\u0452",DJcy:"\u0402",dlcorn:"\u231E",dlcrop:"\u230D",dollar:"$",dopf:"\uD835\uDD55",Dopf:"\uD835\uDD3B",dot:"\u02D9",Dot:"\xa8",DotDot:"\u20DC",doteq:"\u2250",doteqdot:"\u2251",DotEqual:"\u2250",dotminus:"\u2238",dotplus:"\u2214",dotsquare:"\u22A1",doublebarwedge:"\u2306",DoubleContourIntegral:"\u222F",DoubleDot:"\xa8",DoubleDownArrow:"\u21D3",DoubleLeftArrow:"\u21D0",DoubleLeftRightArrow:"\u21D4",DoubleLeftTee:"\u2AE4",DoubleLongLeftArrow:"\u27F8",DoubleLongLeftRightArrow:"\u27FA",DoubleLongRightArrow:"\u27F9",DoubleRightArrow:"\u21D2",DoubleRightTee:"\u22A8",DoubleUpArrow:"\u21D1",DoubleUpDownArrow:"\u21D5",DoubleVerticalBar:"\u2225",downarrow:"\u2193",Downarrow:"\u21D3",DownArrow:"\u2193",DownArrowBar:"\u2913",DownArrowUpArrow:"\u21F5",DownBreve:"\u0311",downdownarrows:"\u21CA",downharpoonleft:"\u21C3",downharpoonright:"\u21C2",DownLeftRightVector:"\u2950",DownLeftTeeVector:"\u295E",DownLeftVector:"\u21BD",DownLeftVectorBar:"\u2956",DownRightTeeVector:"\u295F",DownRightVector:"\u21C1",DownRightVectorBar:"\u2957",DownTee:"\u22A4",DownTeeArrow:"\u21A7",drbkarow:"\u2910",drcorn:"\u231F",drcrop:"\u230C",dscr:"\uD835\uDCB9",Dscr:"\uD835\uDC9F",dscy:"\u0455",DScy:"\u0405",dsol:"\u29F6",dstrok:"\u0111",Dstrok:"\u0110",dtdot:"\u22F1",dtri:"\u25BF",dtrif:"\u25BE",duarr:"\u21F5",duhar:"\u296F",dwangle:"\u29A6",dzcy:"\u045F",DZcy:"\u040F",dzigrarr:"\u27FF",eacute:"\xe9",Eacute:"\xc9",easter:"\u2A6E",ecaron:"\u011B",Ecaron:"\u011A",ecir:"\u2256",ecirc:"\xea",Ecirc:"\xca",ecolon:"\u2255",ecy:"\u044D",Ecy:"\u042D",eDDot:"\u2A77",edot:"\u0117",eDot:"\u2251",Edot:"\u0116",ee:"\u2147",efDot:"\u2252",efr:"\uD835\uDD22",Efr:"\uD835\uDD08",eg:"\u2A9A",egrave:"\xe8",Egrave:"\xc8",egs:"\u2A96",egsdot:"\u2A98",el:"\u2A99",Element:"\u2208",elinters:"\u23E7",ell:"\u2113",els:"\u2A95",elsdot:"\u2A97",emacr:"\u0113",Emacr:"\u0112",empty:"\u2205",emptyset:"\u2205",EmptySmallSquare:"\u25FB",emptyv:"\u2205",EmptyVerySmallSquare:"\u25AB",emsp:"\u2003",emsp13:"\u2004",emsp14:"\u2005",eng:"\u014B",ENG:"\u014A",ensp:"\u2002",eogon:"\u0119",Eogon:"\u0118",eopf:"\uD835\uDD56",Eopf:"\uD835\uDD3C",epar:"\u22D5",eparsl:"\u29E3",eplus:"\u2A71",epsi:"\u03B5",epsilon:"\u03B5",Epsilon:"\u0395",epsiv:"\u03F5",eqcirc:"\u2256",eqcolon:"\u2255",eqsim:"\u2242",eqslantgtr:"\u2A96",eqslantless:"\u2A95",Equal:"\u2A75",equals:"=",EqualTilde:"\u2242",equest:"\u225F",Equilibrium:"\u21CC",equiv:"\u2261",equivDD:"\u2A78",eqvparsl:"\u29E5",erarr:"\u2971",erDot:"\u2253",escr:"\u212F",Escr:"\u2130",esdot:"\u2250",esim:"\u2242",Esim:"\u2A73",eta:"\u03B7",Eta:"\u0397",eth:"\xf0",ETH:"\xd0",euml:"\xeb",Euml:"\xcb",euro:"\u20AC",excl:"!",exist:"\u2203",Exists:"\u2203",expectation:"\u2130",exponentiale:"\u2147",ExponentialE:"\u2147",fallingdotseq:"\u2252",fcy:"\u0444",Fcy:"\u0424",female:"\u2640",ffilig:"\uFB03",fflig:"\uFB00",ffllig:"\uFB04",ffr:"\uD835\uDD23",Ffr:"\uD835\uDD09",filig:"\uFB01",FilledSmallSquare:"\u25FC",FilledVerySmallSquare:"\u25AA",fjlig:"fj",flat:"\u266D",fllig:"\uFB02",fltns:"\u25B1",fnof:"\u0192",fopf:"\uD835\uDD57",Fopf:"\uD835\uDD3D",forall:"\u2200",ForAll:"\u2200",fork:"\u22D4",forkv:"\u2AD9",Fouriertrf:"\u2131",fpartint:"\u2A0D",frac12:"\xbd",frac13:"\u2153",frac14:"\xbc",frac15:"\u2155",frac16:"\u2159",frac18:"\u215B",frac23:"\u2154",frac25:"\u2156",frac34:"\xbe",frac35:"\u2157",frac38:"\u215C",frac45:"\u2158",frac56:"\u215A",frac58:"\u215D",frac78:"\u215E",frasl:"\u2044",frown:"\u2322",fscr:"\uD835\uDCBB",Fscr:"\u2131",gacute:"\u01F5",gamma:"\u03B3",Gamma:"\u0393",gammad:"\u03DD",Gammad:"\u03DC",gap:"\u2A86",gbreve:"\u011F",Gbreve:"\u011E",Gcedil:"\u0122",gcirc:"\u011D",Gcirc:"\u011C",gcy:"\u0433",Gcy:"\u0413",gdot:"\u0121",Gdot:"\u0120",ge:"\u2265",gE:"\u2267",gel:"\u22DB",gEl:"\u2A8C",geq:"\u2265",geqq:"\u2267",geqslant:"\u2A7E",ges:"\u2A7E",gescc:"\u2AA9",gesdot:"\u2A80",gesdoto:"\u2A82",gesdotol:"\u2A84",gesl:"\u22DB\uFE00",gesles:"\u2A94",gfr:"\uD835\uDD24",Gfr:"\uD835\uDD0A",gg:"\u226B",Gg:"\u22D9",ggg:"\u22D9",gimel:"\u2137",gjcy:"\u0453",GJcy:"\u0403",gl:"\u2277",gla:"\u2AA5",glE:"\u2A92",glj:"\u2AA4",gnap:"\u2A8A",gnapprox:"\u2A8A",gne:"\u2A88",gnE:"\u2269",gneq:"\u2A88",gneqq:"\u2269",gnsim:"\u22E7",gopf:"\uD835\uDD58",Gopf:"\uD835\uDD3E",grave:"`",GreaterEqual:"\u2265",GreaterEqualLess:"\u22DB",GreaterFullEqual:"\u2267",GreaterGreater:"\u2AA2",GreaterLess:"\u2277",GreaterSlantEqual:"\u2A7E",GreaterTilde:"\u2273",gscr:"\u210A",Gscr:"\uD835\uDCA2",gsim:"\u2273",gsime:"\u2A8E",gsiml:"\u2A90",gt:">",Gt:"\u226B",GT:">",gtcc:"\u2AA7",gtcir:"\u2A7A",gtdot:"\u22D7",gtlPar:"\u2995",gtquest:"\u2A7C",gtrapprox:"\u2A86",gtrarr:"\u2978",gtrdot:"\u22D7",gtreqless:"\u22DB",gtreqqless:"\u2A8C",gtrless:"\u2277",gtrsim:"\u2273",gvertneqq:"\u2269\uFE00",gvnE:"\u2269\uFE00",Hacek:"\u02C7",hairsp:"\u200A",half:"\xbd",hamilt:"\u210B",hardcy:"\u044A",HARDcy:"\u042A",harr:"\u2194",hArr:"\u21D4",harrcir:"\u2948",harrw:"\u21AD",Hat:"^",hbar:"\u210F",hcirc:"\u0125",Hcirc:"\u0124",hearts:"\u2665",heartsuit:"\u2665",hellip:"\u2026",hercon:"\u22B9",hfr:"\uD835\uDD25",Hfr:"\u210C",HilbertSpace:"\u210B",hksearow:"\u2925",hkswarow:"\u2926",hoarr:"\u21FF",homtht:"\u223B",hookleftarrow:"\u21A9",hookrightarrow:"\u21AA",hopf:"\uD835\uDD59",Hopf:"\u210D",horbar:"\u2015",HorizontalLine:"\u2500",hscr:"\uD835\uDCBD",Hscr:"\u210B",hslash:"\u210F",hstrok:"\u0127",Hstrok:"\u0126",HumpDownHump:"\u224E",HumpEqual:"\u224F",hybull:"\u2043",hyphen:"\u2010",iacute:"\xed",Iacute:"\xcd",ic:"\u2063",icirc:"\xee",Icirc:"\xce",icy:"\u0438",Icy:"\u0418",Idot:"\u0130",iecy:"\u0435",IEcy:"\u0415",iexcl:"\xa1",iff:"\u21D4",ifr:"\uD835\uDD26",Ifr:"\u2111",igrave:"\xec",Igrave:"\xcc",ii:"\u2148",iiiint:"\u2A0C",iiint:"\u222D",iinfin:"\u29DC",iiota:"\u2129",ijlig:"\u0133",IJlig:"\u0132",Im:"\u2111",imacr:"\u012B",Imacr:"\u012A",image:"\u2111",ImaginaryI:"\u2148",imagline:"\u2110",imagpart:"\u2111",imath:"\u0131",imof:"\u22B7",imped:"\u01B5",Implies:"\u21D2",in:"\u2208",incare:"\u2105",infin:"\u221E",infintie:"\u29DD",inodot:"\u0131",int:"\u222B",Int:"\u222C",intcal:"\u22BA",integers:"\u2124",Integral:"\u222B",intercal:"\u22BA",Intersection:"\u22C2",intlarhk:"\u2A17",intprod:"\u2A3C",InvisibleComma:"\u2063",InvisibleTimes:"\u2062",iocy:"\u0451",IOcy:"\u0401",iogon:"\u012F",Iogon:"\u012E",iopf:"\uD835\uDD5A",Iopf:"\uD835\uDD40",iota:"\u03B9",Iota:"\u0399",iprod:"\u2A3C",iquest:"\xbf",iscr:"\uD835\uDCBE",Iscr:"\u2110",isin:"\u2208",isindot:"\u22F5",isinE:"\u22F9",isins:"\u22F4",isinsv:"\u22F3",isinv:"\u2208",it:"\u2062",itilde:"\u0129",Itilde:"\u0128",iukcy:"\u0456",Iukcy:"\u0406",iuml:"\xef",Iuml:"\xcf",jcirc:"\u0135",Jcirc:"\u0134",jcy:"\u0439",Jcy:"\u0419",jfr:"\uD835\uDD27",Jfr:"\uD835\uDD0D",jmath:"\u0237",jopf:"\uD835\uDD5B",Jopf:"\uD835\uDD41",jscr:"\uD835\uDCBF",Jscr:"\uD835\uDCA5",jsercy:"\u0458",Jsercy:"\u0408",jukcy:"\u0454",Jukcy:"\u0404",kappa:"\u03BA",Kappa:"\u039A",kappav:"\u03F0",kcedil:"\u0137",Kcedil:"\u0136",kcy:"\u043A",Kcy:"\u041A",kfr:"\uD835\uDD28",Kfr:"\uD835\uDD0E",kgreen:"\u0138",khcy:"\u0445",KHcy:"\u0425",kjcy:"\u045C",KJcy:"\u040C",kopf:"\uD835\uDD5C",Kopf:"\uD835\uDD42",kscr:"\uD835\uDCC0",Kscr:"\uD835\uDCA6",lAarr:"\u21DA",lacute:"\u013A",Lacute:"\u0139",laemptyv:"\u29B4",lagran:"\u2112",lambda:"\u03BB",Lambda:"\u039B",lang:"\u27E8",Lang:"\u27EA",langd:"\u2991",langle:"\u27E8",lap:"\u2A85",Laplacetrf:"\u2112",laquo:"\xab",larr:"\u2190",lArr:"\u21D0",Larr:"\u219E",larrb:"\u21E4",larrbfs:"\u291F",larrfs:"\u291D",larrhk:"\u21A9",larrlp:"\u21AB",larrpl:"\u2939",larrsim:"\u2973",larrtl:"\u21A2",lat:"\u2AAB",latail:"\u2919",lAtail:"\u291B",late:"\u2AAD",lates:"\u2AAD\uFE00",lbarr:"\u290C",lBarr:"\u290E",lbbrk:"\u2772",lbrace:"{",lbrack:"[",lbrke:"\u298B",lbrksld:"\u298F",lbrkslu:"\u298D",lcaron:"\u013E",Lcaron:"\u013D",lcedil:"\u013C",Lcedil:"\u013B",lceil:"\u2308",lcub:"{",lcy:"\u043B",Lcy:"\u041B",ldca:"\u2936",ldquo:"\u201C",ldquor:"\u201E",ldrdhar:"\u2967",ldrushar:"\u294B",ldsh:"\u21B2",le:"\u2264",lE:"\u2266",LeftAngleBracket:"\u27E8",leftarrow:"\u2190",Leftarrow:"\u21D0",LeftArrow:"\u2190",LeftArrowBar:"\u21E4",LeftArrowRightArrow:"\u21C6",leftarrowtail:"\u21A2",LeftCeiling:"\u2308",LeftDoubleBracket:"\u27E6",LeftDownTeeVector:"\u2961",LeftDownVector:"\u21C3",LeftDownVectorBar:"\u2959",LeftFloor:"\u230A",leftharpoondown:"\u21BD",leftharpoonup:"\u21BC",leftleftarrows:"\u21C7",leftrightarrow:"\u2194",Leftrightarrow:"\u21D4",LeftRightArrow:"\u2194",leftrightarrows:"\u21C6",leftrightharpoons:"\u21CB",leftrightsquigarrow:"\u21AD",LeftRightVector:"\u294E",LeftTee:"\u22A3",LeftTeeArrow:"\u21A4",LeftTeeVector:"\u295A",leftthreetimes:"\u22CB",LeftTriangle:"\u22B2",LeftTriangleBar:"\u29CF",LeftTriangleEqual:"\u22B4",LeftUpDownVector:"\u2951",LeftUpTeeVector:"\u2960",LeftUpVector:"\u21BF",LeftUpVectorBar:"\u2958",LeftVector:"\u21BC",LeftVectorBar:"\u2952",leg:"\u22DA",lEg:"\u2A8B",leq:"\u2264",leqq:"\u2266",leqslant:"\u2A7D",les:"\u2A7D",lescc:"\u2AA8",lesdot:"\u2A7F",lesdoto:"\u2A81",lesdotor:"\u2A83",lesg:"\u22DA\uFE00",lesges:"\u2A93",lessapprox:"\u2A85",lessdot:"\u22D6",lesseqgtr:"\u22DA",lesseqqgtr:"\u2A8B",LessEqualGreater:"\u22DA",LessFullEqual:"\u2266",LessGreater:"\u2276",lessgtr:"\u2276",LessLess:"\u2AA1",lesssim:"\u2272",LessSlantEqual:"\u2A7D",LessTilde:"\u2272",lfisht:"\u297C",lfloor:"\u230A",lfr:"\uD835\uDD29",Lfr:"\uD835\uDD0F",lg:"\u2276",lgE:"\u2A91",lHar:"\u2962",lhard:"\u21BD",lharu:"\u21BC",lharul:"\u296A",lhblk:"\u2584",ljcy:"\u0459",LJcy:"\u0409",ll:"\u226A",Ll:"\u22D8",llarr:"\u21C7",llcorner:"\u231E",Lleftarrow:"\u21DA",llhard:"\u296B",lltri:"\u25FA",lmidot:"\u0140",Lmidot:"\u013F",lmoust:"\u23B0",lmoustache:"\u23B0",lnap:"\u2A89",lnapprox:"\u2A89",lne:"\u2A87",lnE:"\u2268",lneq:"\u2A87",lneqq:"\u2268",lnsim:"\u22E6",loang:"\u27EC",loarr:"\u21FD",lobrk:"\u27E6",longleftarrow:"\u27F5",Longleftarrow:"\u27F8",LongLeftArrow:"\u27F5",longleftrightarrow:"\u27F7",Longleftrightarrow:"\u27FA",LongLeftRightArrow:"\u27F7",longmapsto:"\u27FC",longrightarrow:"\u27F6",Longrightarrow:"\u27F9",LongRightArrow:"\u27F6",looparrowleft:"\u21AB",looparrowright:"\u21AC",lopar:"\u2985",lopf:"\uD835\uDD5D",Lopf:"\uD835\uDD43",loplus:"\u2A2D",lotimes:"\u2A34",lowast:"\u2217",lowbar:"_",LowerLeftArrow:"\u2199",LowerRightArrow:"\u2198",loz:"\u25CA",lozenge:"\u25CA",lozf:"\u29EB",lpar:"(",lparlt:"\u2993",lrarr:"\u21C6",lrcorner:"\u231F",lrhar:"\u21CB",lrhard:"\u296D",lrm:"\u200E",lrtri:"\u22BF",lsaquo:"\u2039",lscr:"\uD835\uDCC1",Lscr:"\u2112",lsh:"\u21B0",Lsh:"\u21B0",lsim:"\u2272",lsime:"\u2A8D",lsimg:"\u2A8F",lsqb:"[",lsquo:"\u2018",lsquor:"\u201A",lstrok:"\u0142",Lstrok:"\u0141",lt:"<",Lt:"\u226A",LT:"<",ltcc:"\u2AA6",ltcir:"\u2A79",ltdot:"\u22D6",lthree:"\u22CB",ltimes:"\u22C9",ltlarr:"\u2976",ltquest:"\u2A7B",ltri:"\u25C3",ltrie:"\u22B4",ltrif:"\u25C2",ltrPar:"\u2996",lurdshar:"\u294A",luruhar:"\u2966",lvertneqq:"\u2268\uFE00",lvnE:"\u2268\uFE00",macr:"\xaf",male:"\u2642",malt:"\u2720",maltese:"\u2720",map:"\u21A6",Map:"\u2905",mapsto:"\u21A6",mapstodown:"\u21A7",mapstoleft:"\u21A4",mapstoup:"\u21A5",marker:"\u25AE",mcomma:"\u2A29",mcy:"\u043C",Mcy:"\u041C",mdash:"\u2014",mDDot:"\u223A",measuredangle:"\u2221",MediumSpace:"\u205F",Mellintrf:"\u2133",mfr:"\uD835\uDD2A",Mfr:"\uD835\uDD10",mho:"\u2127",micro:"\xb5",mid:"\u2223",midast:"*",midcir:"\u2AF0",middot:"\xb7",minus:"\u2212",minusb:"\u229F",minusd:"\u2238",minusdu:"\u2A2A",MinusPlus:"\u2213",mlcp:"\u2ADB",mldr:"\u2026",mnplus:"\u2213",models:"\u22A7",mopf:"\uD835\uDD5E",Mopf:"\uD835\uDD44",mp:"\u2213",mscr:"\uD835\uDCC2",Mscr:"\u2133",mstpos:"\u223E",mu:"\u03BC",Mu:"\u039C",multimap:"\u22B8",mumap:"\u22B8",nabla:"\u2207",nacute:"\u0144",Nacute:"\u0143",nang:"\u2220\u20D2",nap:"\u2249",napE:"\u2A70\u0338",napid:"\u224B\u0338",napos:"\u0149",napprox:"\u2249",natur:"\u266E",natural:"\u266E",naturals:"\u2115",nbsp:"\xa0",nbump:"\u224E\u0338",nbumpe:"\u224F\u0338",ncap:"\u2A43",ncaron:"\u0148",Ncaron:"\u0147",ncedil:"\u0146",Ncedil:"\u0145",ncong:"\u2247",ncongdot:"\u2A6D\u0338",ncup:"\u2A42",ncy:"\u043D",Ncy:"\u041D",ndash:"\u2013",ne:"\u2260",nearhk:"\u2924",nearr:"\u2197",neArr:"\u21D7",nearrow:"\u2197",nedot:"\u2250\u0338",NegativeMediumSpace:"\u200B",NegativeThickSpace:"\u200B",NegativeThinSpace:"\u200B",NegativeVeryThinSpace:"\u200B",nequiv:"\u2262",nesear:"\u2928",nesim:"\u2242\u0338",NestedGreaterGreater:"\u226B",NestedLessLess:"\u226A",NewLine:"\n",nexist:"\u2204",nexists:"\u2204",nfr:"\uD835\uDD2B",Nfr:"\uD835\uDD11",nge:"\u2271",ngE:"\u2267\u0338",ngeq:"\u2271",ngeqq:"\u2267\u0338",ngeqslant:"\u2A7E\u0338",nges:"\u2A7E\u0338",nGg:"\u22D9\u0338",ngsim:"\u2275",ngt:"\u226F",nGt:"\u226B\u20D2",ngtr:"\u226F",nGtv:"\u226B\u0338",nharr:"\u21AE",nhArr:"\u21CE",nhpar:"\u2AF2",ni:"\u220B",nis:"\u22FC",nisd:"\u22FA",niv:"\u220B",njcy:"\u045A",NJcy:"\u040A",nlarr:"\u219A",nlArr:"\u21CD",nldr:"\u2025",nle:"\u2270",nlE:"\u2266\u0338",nleftarrow:"\u219A",nLeftarrow:"\u21CD",nleftrightarrow:"\u21AE",nLeftrightarrow:"\u21CE",nleq:"\u2270",nleqq:"\u2266\u0338",nleqslant:"\u2A7D\u0338",nles:"\u2A7D\u0338",nless:"\u226E",nLl:"\u22D8\u0338",nlsim:"\u2274",nlt:"\u226E",nLt:"\u226A\u20D2",nltri:"\u22EA",nltrie:"\u22EC",nLtv:"\u226A\u0338",nmid:"\u2224",NoBreak:"\u2060",NonBreakingSpace:"\xa0",nopf:"\uD835\uDD5F",Nopf:"\u2115",not:"\xac",Not:"\u2AEC",NotCongruent:"\u2262",NotCupCap:"\u226D",NotDoubleVerticalBar:"\u2226",NotElement:"\u2209",NotEqual:"\u2260",NotEqualTilde:"\u2242\u0338",NotExists:"\u2204",NotGreater:"\u226F",NotGreaterEqual:"\u2271",NotGreaterFullEqual:"\u2267\u0338",NotGreaterGreater:"\u226B\u0338",NotGreaterLess:"\u2279",NotGreaterSlantEqual:"\u2A7E\u0338",NotGreaterTilde:"\u2275",NotHumpDownHump:"\u224E\u0338",NotHumpEqual:"\u224F\u0338",notin:"\u2209",notindot:"\u22F5\u0338",notinE:"\u22F9\u0338",notinva:"\u2209",notinvb:"\u22F7",notinvc:"\u22F6",NotLeftTriangle:"\u22EA",NotLeftTriangleBar:"\u29CF\u0338",NotLeftTriangleEqual:"\u22EC",NotLess:"\u226E",NotLessEqual:"\u2270",NotLessGreater:"\u2278",NotLessLess:"\u226A\u0338",NotLessSlantEqual:"\u2A7D\u0338",NotLessTilde:"\u2274",NotNestedGreaterGreater:"\u2AA2\u0338",NotNestedLessLess:"\u2AA1\u0338",notni:"\u220C",notniva:"\u220C",notnivb:"\u22FE",notnivc:"\u22FD",NotPrecedes:"\u2280",NotPrecedesEqual:"\u2AAF\u0338",NotPrecedesSlantEqual:"\u22E0",NotReverseElement:"\u220C",NotRightTriangle:"\u22EB",NotRightTriangleBar:"\u29D0\u0338",NotRightTriangleEqual:"\u22ED",NotSquareSubset:"\u228F\u0338",NotSquareSubsetEqual:"\u22E2",NotSquareSuperset:"\u2290\u0338",NotSquareSupersetEqual:"\u22E3",NotSubset:"\u2282\u20D2",NotSubsetEqual:"\u2288",NotSucceeds:"\u2281",NotSucceedsEqual:"\u2AB0\u0338",NotSucceedsSlantEqual:"\u22E1",NotSucceedsTilde:"\u227F\u0338",NotSuperset:"\u2283\u20D2",NotSupersetEqual:"\u2289",NotTilde:"\u2241",NotTildeEqual:"\u2244",NotTildeFullEqual:"\u2247",NotTildeTilde:"\u2249",NotVerticalBar:"\u2224",npar:"\u2226",nparallel:"\u2226",nparsl:"\u2AFD\u20E5",npart:"\u2202\u0338",npolint:"\u2A14",npr:"\u2280",nprcue:"\u22E0",npre:"\u2AAF\u0338",nprec:"\u2280",npreceq:"\u2AAF\u0338",nrarr:"\u219B",nrArr:"\u21CF",nrarrc:"\u2933\u0338",nrarrw:"\u219D\u0338",nrightarrow:"\u219B",nRightarrow:"\u21CF",nrtri:"\u22EB",nrtrie:"\u22ED",nsc:"\u2281",nsccue:"\u22E1",nsce:"\u2AB0\u0338",nscr:"\uD835\uDCC3",Nscr:"\uD835\uDCA9",nshortmid:"\u2224",nshortparallel:"\u2226",nsim:"\u2241",nsime:"\u2244",nsimeq:"\u2244",nsmid:"\u2224",nspar:"\u2226",nsqsube:"\u22E2",nsqsupe:"\u22E3",nsub:"\u2284",nsube:"\u2288",nsubE:"\u2AC5\u0338",nsubset:"\u2282\u20D2",nsubseteq:"\u2288",nsubseteqq:"\u2AC5\u0338",nsucc:"\u2281",nsucceq:"\u2AB0\u0338",nsup:"\u2285",nsupe:"\u2289",nsupE:"\u2AC6\u0338",nsupset:"\u2283\u20D2",nsupseteq:"\u2289",nsupseteqq:"\u2AC6\u0338",ntgl:"\u2279",ntilde:"\xf1",Ntilde:"\xd1",ntlg:"\u2278",ntriangleleft:"\u22EA",ntrianglelefteq:"\u22EC",ntriangleright:"\u22EB",ntrianglerighteq:"\u22ED",nu:"\u03BD",Nu:"\u039D",num:"#",numero:"\u2116",numsp:"\u2007",nvap:"\u224D\u20D2",nvdash:"\u22AC",nvDash:"\u22AD",nVdash:"\u22AE",nVDash:"\u22AF",nvge:"\u2265\u20D2",nvgt:">\u20D2",nvHarr:"\u2904",nvinfin:"\u29DE",nvlArr:"\u2902",nvle:"\u2264\u20D2",nvlt:"<\u20D2",nvltrie:"\u22B4\u20D2",nvrArr:"\u2903",nvrtrie:"\u22B5\u20D2",nvsim:"\u223C\u20D2",nwarhk:"\u2923",nwarr:"\u2196",nwArr:"\u21D6",nwarrow:"\u2196",nwnear:"\u2927",oacute:"\xf3",Oacute:"\xd3",oast:"\u229B",ocir:"\u229A",ocirc:"\xf4",Ocirc:"\xd4",ocy:"\u043E",Ocy:"\u041E",odash:"\u229D",odblac:"\u0151",Odblac:"\u0150",odiv:"\u2A38",odot:"\u2299",odsold:"\u29BC",oelig:"\u0153",OElig:"\u0152",ofcir:"\u29BF",ofr:"\uD835\uDD2C",Ofr:"\uD835\uDD12",ogon:"\u02DB",ograve:"\xf2",Ograve:"\xd2",ogt:"\u29C1",ohbar:"\u29B5",ohm:"\u03A9",oint:"\u222E",olarr:"\u21BA",olcir:"\u29BE",olcross:"\u29BB",oline:"\u203E",olt:"\u29C0",omacr:"\u014D",Omacr:"\u014C",omega:"\u03C9",Omega:"\u03A9",omicron:"\u03BF",Omicron:"\u039F",omid:"\u29B6",ominus:"\u2296",oopf:"\uD835\uDD60",Oopf:"\uD835\uDD46",opar:"\u29B7",OpenCurlyDoubleQuote:"\u201C",OpenCurlyQuote:"\u2018",operp:"\u29B9",oplus:"\u2295",or:"\u2228",Or:"\u2A54",orarr:"\u21BB",ord:"\u2A5D",order:"\u2134",orderof:"\u2134",ordf:"\xaa",ordm:"\xba",origof:"\u22B6",oror:"\u2A56",orslope:"\u2A57",orv:"\u2A5B",oS:"\u24C8",oscr:"\u2134",Oscr:"\uD835\uDCAA",oslash:"\xf8",Oslash:"\xd8",osol:"\u2298",otilde:"\xf5",Otilde:"\xd5",otimes:"\u2297",Otimes:"\u2A37",otimesas:"\u2A36",ouml:"\xf6",Ouml:"\xd6",ovbar:"\u233D",OverBar:"\u203E",OverBrace:"\u23DE",OverBracket:"\u23B4",OverParenthesis:"\u23DC",par:"\u2225",para:"\xb6",parallel:"\u2225",parsim:"\u2AF3",parsl:"\u2AFD",part:"\u2202",PartialD:"\u2202",pcy:"\u043F",Pcy:"\u041F",percnt:"%",period:".",permil:"\u2030",perp:"\u22A5",pertenk:"\u2031",pfr:"\uD835\uDD2D",Pfr:"\uD835\uDD13",phi:"\u03C6",Phi:"\u03A6",phiv:"\u03D5",phmmat:"\u2133",phone:"\u260E",pi:"\u03C0",Pi:"\u03A0",pitchfork:"\u22D4",piv:"\u03D6",planck:"\u210F",planckh:"\u210E",plankv:"\u210F",plus:"+",plusacir:"\u2A23",plusb:"\u229E",pluscir:"\u2A22",plusdo:"\u2214",plusdu:"\u2A25",pluse:"\u2A72",PlusMinus:"\xb1",plusmn:"\xb1",plussim:"\u2A26",plustwo:"\u2A27",pm:"\xb1",Poincareplane:"\u210C",pointint:"\u2A15",popf:"\uD835\uDD61",Popf:"\u2119",pound:"\xa3",pr:"\u227A",Pr:"\u2ABB",prap:"\u2AB7",prcue:"\u227C",pre:"\u2AAF",prE:"\u2AB3",prec:"\u227A",precapprox:"\u2AB7",preccurlyeq:"\u227C",Precedes:"\u227A",PrecedesEqual:"\u2AAF",PrecedesSlantEqual:"\u227C",PrecedesTilde:"\u227E",preceq:"\u2AAF",precnapprox:"\u2AB9",precneqq:"\u2AB5",precnsim:"\u22E8",precsim:"\u227E",prime:"\u2032",Prime:"\u2033",primes:"\u2119",prnap:"\u2AB9",prnE:"\u2AB5",prnsim:"\u22E8",prod:"\u220F",Product:"\u220F",profalar:"\u232E",profline:"\u2312",profsurf:"\u2313",prop:"\u221D",Proportion:"\u2237",Proportional:"\u221D",propto:"\u221D",prsim:"\u227E",prurel:"\u22B0",pscr:"\uD835\uDCC5",Pscr:"\uD835\uDCAB",psi:"\u03C8",Psi:"\u03A8",puncsp:"\u2008",qfr:"\uD835\uDD2E",Qfr:"\uD835\uDD14",qint:"\u2A0C",qopf:"\uD835\uDD62",Qopf:"\u211A",qprime:"\u2057",qscr:"\uD835\uDCC6",Qscr:"\uD835\uDCAC",quaternions:"\u210D",quatint:"\u2A16",quest:"?",questeq:"\u225F",quot:'"',QUOT:'"',rAarr:"\u21DB",race:"\u223D\u0331",racute:"\u0155",Racute:"\u0154",radic:"\u221A",raemptyv:"\u29B3",rang:"\u27E9",Rang:"\u27EB",rangd:"\u2992",range:"\u29A5",rangle:"\u27E9",raquo:"\xbb",rarr:"\u2192",rArr:"\u21D2",Rarr:"\u21A0",rarrap:"\u2975",rarrb:"\u21E5",rarrbfs:"\u2920",rarrc:"\u2933",rarrfs:"\u291E",rarrhk:"\u21AA",rarrlp:"\u21AC",rarrpl:"\u2945",rarrsim:"\u2974",rarrtl:"\u21A3",Rarrtl:"\u2916",rarrw:"\u219D",ratail:"\u291A",rAtail:"\u291C",ratio:"\u2236",rationals:"\u211A",rbarr:"\u290D",rBarr:"\u290F",RBarr:"\u2910",rbbrk:"\u2773",rbrace:"}",rbrack:"]",rbrke:"\u298C",rbrksld:"\u298E",rbrkslu:"\u2990",rcaron:"\u0159",Rcaron:"\u0158",rcedil:"\u0157",Rcedil:"\u0156",rceil:"\u2309",rcub:"}",rcy:"\u0440",Rcy:"\u0420",rdca:"\u2937",rdldhar:"\u2969",rdquo:"\u201D",rdquor:"\u201D",rdsh:"\u21B3",Re:"\u211C",real:"\u211C",realine:"\u211B",realpart:"\u211C",reals:"\u211D",rect:"\u25AD",reg:"\xae",REG:"\xae",ReverseElement:"\u220B",ReverseEquilibrium:"\u21CB",ReverseUpEquilibrium:"\u296F",rfisht:"\u297D",rfloor:"\u230B",rfr:"\uD835\uDD2F",Rfr:"\u211C",rHar:"\u2964",rhard:"\u21C1",rharu:"\u21C0",rharul:"\u296C",rho:"\u03C1",Rho:"\u03A1",rhov:"\u03F1",RightAngleBracket:"\u27E9",rightarrow:"\u2192",Rightarrow:"\u21D2",RightArrow:"\u2192",RightArrowBar:"\u21E5",RightArrowLeftArrow:"\u21C4",rightarrowtail:"\u21A3",RightCeiling:"\u2309",RightDoubleBracket:"\u27E7",RightDownTeeVector:"\u295D",RightDownVector:"\u21C2",RightDownVectorBar:"\u2955",RightFloor:"\u230B",rightharpoondown:"\u21C1",rightharpoonup:"\u21C0",rightleftarrows:"\u21C4",rightleftharpoons:"\u21CC",rightrightarrows:"\u21C9",rightsquigarrow:"\u219D",RightTee:"\u22A2",RightTeeArrow:"\u21A6",RightTeeVector:"\u295B",rightthreetimes:"\u22CC",RightTriangle:"\u22B3",RightTriangleBar:"\u29D0",RightTriangleEqual:"\u22B5",RightUpDownVector:"\u294F",RightUpTeeVector:"\u295C",RightUpVector:"\u21BE",RightUpVectorBar:"\u2954",RightVector:"\u21C0",RightVectorBar:"\u2953",ring:"\u02DA",risingdotseq:"\u2253",rlarr:"\u21C4",rlhar:"\u21CC",rlm:"\u200F",rmoust:"\u23B1",rmoustache:"\u23B1",rnmid:"\u2AEE",roang:"\u27ED",roarr:"\u21FE",robrk:"\u27E7",ropar:"\u2986",ropf:"\uD835\uDD63",Ropf:"\u211D",roplus:"\u2A2E",rotimes:"\u2A35",RoundImplies:"\u2970",rpar:")",rpargt:"\u2994",rppolint:"\u2A12",rrarr:"\u21C9",Rrightarrow:"\u21DB",rsaquo:"\u203A",rscr:"\uD835\uDCC7",Rscr:"\u211B",rsh:"\u21B1",Rsh:"\u21B1",rsqb:"]",rsquo:"\u2019",rsquor:"\u2019",rthree:"\u22CC",rtimes:"\u22CA",rtri:"\u25B9",rtrie:"\u22B5",rtrif:"\u25B8",rtriltri:"\u29CE",RuleDelayed:"\u29F4",ruluhar:"\u2968",rx:"\u211E",sacute:"\u015B",Sacute:"\u015A",sbquo:"\u201A",sc:"\u227B",Sc:"\u2ABC",scap:"\u2AB8",scaron:"\u0161",Scaron:"\u0160",sccue:"\u227D",sce:"\u2AB0",scE:"\u2AB4",scedil:"\u015F",Scedil:"\u015E",scirc:"\u015D",Scirc:"\u015C",scnap:"\u2ABA",scnE:"\u2AB6",scnsim:"\u22E9",scpolint:"\u2A13",scsim:"\u227F",scy:"\u0441",Scy:"\u0421",sdot:"\u22C5",sdotb:"\u22A1",sdote:"\u2A66",searhk:"\u2925",searr:"\u2198",seArr:"\u21D8",searrow:"\u2198",sect:"\xa7",semi:";",seswar:"\u2929",setminus:"\u2216",setmn:"\u2216",sext:"\u2736",sfr:"\uD835\uDD30",Sfr:"\uD835\uDD16",sfrown:"\u2322",sharp:"\u266F",shchcy:"\u0449",SHCHcy:"\u0429",shcy:"\u0448",SHcy:"\u0428",ShortDownArrow:"\u2193",ShortLeftArrow:"\u2190",shortmid:"\u2223",shortparallel:"\u2225",ShortRightArrow:"\u2192",ShortUpArrow:"\u2191",shy:"\xad",sigma:"\u03C3",Sigma:"\u03A3",sigmaf:"\u03C2",sigmav:"\u03C2",sim:"\u223C",simdot:"\u2A6A",sime:"\u2243",simeq:"\u2243",simg:"\u2A9E",simgE:"\u2AA0",siml:"\u2A9D",simlE:"\u2A9F",simne:"\u2246",simplus:"\u2A24",simrarr:"\u2972",slarr:"\u2190",SmallCircle:"\u2218",smallsetminus:"\u2216",smashp:"\u2A33",smeparsl:"\u29E4",smid:"\u2223",smile:"\u2323",smt:"\u2AAA",smte:"\u2AAC",smtes:"\u2AAC\uFE00",softcy:"\u044C",SOFTcy:"\u042C",sol:"/",solb:"\u29C4",solbar:"\u233F",sopf:"\uD835\uDD64",Sopf:"\uD835\uDD4A",spades:"\u2660",spadesuit:"\u2660",spar:"\u2225",sqcap:"\u2293",sqcaps:"\u2293\uFE00",sqcup:"\u2294",sqcups:"\u2294\uFE00",Sqrt:"\u221A",sqsub:"\u228F",sqsube:"\u2291",sqsubset:"\u228F",sqsubseteq:"\u2291",sqsup:"\u2290",sqsupe:"\u2292",sqsupset:"\u2290",sqsupseteq:"\u2292",squ:"\u25A1",square:"\u25A1",Square:"\u25A1",SquareIntersection:"\u2293",SquareSubset:"\u228F",SquareSubsetEqual:"\u2291",SquareSuperset:"\u2290",SquareSupersetEqual:"\u2292",SquareUnion:"\u2294",squarf:"\u25AA",squf:"\u25AA",srarr:"\u2192",sscr:"\uD835\uDCC8",Sscr:"\uD835\uDCAE",ssetmn:"\u2216",ssmile:"\u2323",sstarf:"\u22C6",star:"\u2606",Star:"\u22C6",starf:"\u2605",straightepsilon:"\u03F5",straightphi:"\u03D5",strns:"\xaf",sub:"\u2282",Sub:"\u22D0",subdot:"\u2ABD",sube:"\u2286",subE:"\u2AC5",subedot:"\u2AC3",submult:"\u2AC1",subne:"\u228A",subnE:"\u2ACB",subplus:"\u2ABF",subrarr:"\u2979",subset:"\u2282",Subset:"\u22D0",subseteq:"\u2286",subseteqq:"\u2AC5",SubsetEqual:"\u2286",subsetneq:"\u228A",subsetneqq:"\u2ACB",subsim:"\u2AC7",subsub:"\u2AD5",subsup:"\u2AD3",succ:"\u227B",succapprox:"\u2AB8",succcurlyeq:"\u227D",Succeeds:"\u227B",SucceedsEqual:"\u2AB0",SucceedsSlantEqual:"\u227D",SucceedsTilde:"\u227F",succeq:"\u2AB0",succnapprox:"\u2ABA",succneqq:"\u2AB6",succnsim:"\u22E9",succsim:"\u227F",SuchThat:"\u220B",sum:"\u2211",Sum:"\u2211",sung:"\u266A",sup:"\u2283",Sup:"\u22D1",sup1:"\xb9",sup2:"\xb2",sup3:"\xb3",supdot:"\u2ABE",supdsub:"\u2AD8",supe:"\u2287",supE:"\u2AC6",supedot:"\u2AC4",Superset:"\u2283",SupersetEqual:"\u2287",suphsol:"\u27C9",suphsub:"\u2AD7",suplarr:"\u297B",supmult:"\u2AC2",supne:"\u228B",supnE:"\u2ACC",supplus:"\u2AC0",supset:"\u2283",Supset:"\u22D1",supseteq:"\u2287",supseteqq:"\u2AC6",supsetneq:"\u228B",supsetneqq:"\u2ACC",supsim:"\u2AC8",supsub:"\u2AD4",supsup:"\u2AD6",swarhk:"\u2926",swarr:"\u2199",swArr:"\u21D9",swarrow:"\u2199",swnwar:"\u292A",szlig:"\xdf",Tab:"	",target:"\u2316",tau:"\u03C4",Tau:"\u03A4",tbrk:"\u23B4",tcaron:"\u0165",Tcaron:"\u0164",tcedil:"\u0163",Tcedil:"\u0162",tcy:"\u0442",Tcy:"\u0422",tdot:"\u20DB",telrec:"\u2315",tfr:"\uD835\uDD31",Tfr:"\uD835\uDD17",there4:"\u2234",therefore:"\u2234",Therefore:"\u2234",theta:"\u03B8",Theta:"\u0398",thetasym:"\u03D1",thetav:"\u03D1",thickapprox:"\u2248",thicksim:"\u223C",ThickSpace:"\u205F\u200A",thinsp:"\u2009",ThinSpace:"\u2009",thkap:"\u2248",thksim:"\u223C",thorn:"\xfe",THORN:"\xde",tilde:"\u02DC",Tilde:"\u223C",TildeEqual:"\u2243",TildeFullEqual:"\u2245",TildeTilde:"\u2248",times:"\xd7",timesb:"\u22A0",timesbar:"\u2A31",timesd:"\u2A30",tint:"\u222D",toea:"\u2928",top:"\u22A4",topbot:"\u2336",topcir:"\u2AF1",topf:"\uD835\uDD65",Topf:"\uD835\uDD4B",topfork:"\u2ADA",tosa:"\u2929",tprime:"\u2034",trade:"\u2122",TRADE:"\u2122",triangle:"\u25B5",triangledown:"\u25BF",triangleleft:"\u25C3",trianglelefteq:"\u22B4",triangleq:"\u225C",triangleright:"\u25B9",trianglerighteq:"\u22B5",tridot:"\u25EC",trie:"\u225C",triminus:"\u2A3A",TripleDot:"\u20DB",triplus:"\u2A39",trisb:"\u29CD",tritime:"\u2A3B",trpezium:"\u23E2",tscr:"\uD835\uDCC9",Tscr:"\uD835\uDCAF",tscy:"\u0446",TScy:"\u0426",tshcy:"\u045B",TSHcy:"\u040B",tstrok:"\u0167",Tstrok:"\u0166",twixt:"\u226C",twoheadleftarrow:"\u219E",twoheadrightarrow:"\u21A0",uacute:"\xfa",Uacute:"\xda",uarr:"\u2191",uArr:"\u21D1",Uarr:"\u219F",Uarrocir:"\u2949",ubrcy:"\u045E",Ubrcy:"\u040E",ubreve:"\u016D",Ubreve:"\u016C",ucirc:"\xfb",Ucirc:"\xdb",ucy:"\u0443",Ucy:"\u0423",udarr:"\u21C5",udblac:"\u0171",Udblac:"\u0170",udhar:"\u296E",ufisht:"\u297E",ufr:"\uD835\uDD32",Ufr:"\uD835\uDD18",ugrave:"\xf9",Ugrave:"\xd9",uHar:"\u2963",uharl:"\u21BF",uharr:"\u21BE",uhblk:"\u2580",ulcorn:"\u231C",ulcorner:"\u231C",ulcrop:"\u230F",ultri:"\u25F8",umacr:"\u016B",Umacr:"\u016A",uml:"\xa8",UnderBar:"_",UnderBrace:"\u23DF",UnderBracket:"\u23B5",UnderParenthesis:"\u23DD",Union:"\u22C3",UnionPlus:"\u228E",uogon:"\u0173",Uogon:"\u0172",uopf:"\uD835\uDD66",Uopf:"\uD835\uDD4C",uparrow:"\u2191",Uparrow:"\u21D1",UpArrow:"\u2191",UpArrowBar:"\u2912",UpArrowDownArrow:"\u21C5",updownarrow:"\u2195",Updownarrow:"\u21D5",UpDownArrow:"\u2195",UpEquilibrium:"\u296E",upharpoonleft:"\u21BF",upharpoonright:"\u21BE",uplus:"\u228E",UpperLeftArrow:"\u2196",UpperRightArrow:"\u2197",upsi:"\u03C5",Upsi:"\u03D2",upsih:"\u03D2",upsilon:"\u03C5",Upsilon:"\u03A5",UpTee:"\u22A5",UpTeeArrow:"\u21A5",upuparrows:"\u21C8",urcorn:"\u231D",urcorner:"\u231D",urcrop:"\u230E",uring:"\u016F",Uring:"\u016E",urtri:"\u25F9",uscr:"\uD835\uDCCA",Uscr:"\uD835\uDCB0",utdot:"\u22F0",utilde:"\u0169",Utilde:"\u0168",utri:"\u25B5",utrif:"\u25B4",uuarr:"\u21C8",uuml:"\xfc",Uuml:"\xdc",uwangle:"\u29A7",vangrt:"\u299C",varepsilon:"\u03F5",varkappa:"\u03F0",varnothing:"\u2205",varphi:"\u03D5",varpi:"\u03D6",varpropto:"\u221D",varr:"\u2195",vArr:"\u21D5",varrho:"\u03F1",varsigma:"\u03C2",varsubsetneq:"\u228A\uFE00",varsubsetneqq:"\u2ACB\uFE00",varsupsetneq:"\u228B\uFE00",varsupsetneqq:"\u2ACC\uFE00",vartheta:"\u03D1",vartriangleleft:"\u22B2",vartriangleright:"\u22B3",vBar:"\u2AE8",Vbar:"\u2AEB",vBarv:"\u2AE9",vcy:"\u0432",Vcy:"\u0412",vdash:"\u22A2",vDash:"\u22A8",Vdash:"\u22A9",VDash:"\u22AB",Vdashl:"\u2AE6",vee:"\u2228",Vee:"\u22C1",veebar:"\u22BB",veeeq:"\u225A",vellip:"\u22EE",verbar:"|",Verbar:"\u2016",vert:"|",Vert:"\u2016",VerticalBar:"\u2223",VerticalLine:"|",VerticalSeparator:"\u2758",VerticalTilde:"\u2240",VeryThinSpace:"\u200A",vfr:"\uD835\uDD33",Vfr:"\uD835\uDD19",vltri:"\u22B2",vnsub:"\u2282\u20D2",vnsup:"\u2283\u20D2",vopf:"\uD835\uDD67",Vopf:"\uD835\uDD4D",vprop:"\u221D",vrtri:"\u22B3",vscr:"\uD835\uDCCB",Vscr:"\uD835\uDCB1",vsubne:"\u228A\uFE00",vsubnE:"\u2ACB\uFE00",vsupne:"\u228B\uFE00",vsupnE:"\u2ACC\uFE00",Vvdash:"\u22AA",vzigzag:"\u299A",wcirc:"\u0175",Wcirc:"\u0174",wedbar:"\u2A5F",wedge:"\u2227",Wedge:"\u22C0",wedgeq:"\u2259",weierp:"\u2118",wfr:"\uD835\uDD34",Wfr:"\uD835\uDD1A",wopf:"\uD835\uDD68",Wopf:"\uD835\uDD4E",wp:"\u2118",wr:"\u2240",wreath:"\u2240",wscr:"\uD835\uDCCC",Wscr:"\uD835\uDCB2",xcap:"\u22C2",xcirc:"\u25EF",xcup:"\u22C3",xdtri:"\u25BD",xfr:"\uD835\uDD35",Xfr:"\uD835\uDD1B",xharr:"\u27F7",xhArr:"\u27FA",xi:"\u03BE",Xi:"\u039E",xlarr:"\u27F5",xlArr:"\u27F8",xmap:"\u27FC",xnis:"\u22FB",xodot:"\u2A00",xopf:"\uD835\uDD69",Xopf:"\uD835\uDD4F",xoplus:"\u2A01",xotime:"\u2A02",xrarr:"\u27F6",xrArr:"\u27F9",xscr:"\uD835\uDCCD",Xscr:"\uD835\uDCB3",xsqcup:"\u2A06",xuplus:"\u2A04",xutri:"\u25B3",xvee:"\u22C1",xwedge:"\u22C0",yacute:"\xfd",Yacute:"\xdd",yacy:"\u044F",YAcy:"\u042F",ycirc:"\u0177",Ycirc:"\u0176",ycy:"\u044B",Ycy:"\u042B",yen:"\xa5",yfr:"\uD835\uDD36",Yfr:"\uD835\uDD1C",yicy:"\u0457",YIcy:"\u0407",yopf:"\uD835\uDD6A",Yopf:"\uD835\uDD50",yscr:"\uD835\uDCCE",Yscr:"\uD835\uDCB4",yucy:"\u044E",YUcy:"\u042E",yuml:"\xff",Yuml:"\u0178",zacute:"\u017A",Zacute:"\u0179",zcaron:"\u017E",Zcaron:"\u017D",zcy:"\u0437",Zcy:"\u0417",zdot:"\u017C",Zdot:"\u017B",zeetrf:"\u2128",ZeroWidthSpace:"\u200B",zeta:"\u03B6",Zeta:"\u0396",zfr:"\uD835\uDD37",Zfr:"\u2128",zhcy:"\u0436",ZHcy:"\u0416",zigrarr:"\u21DD",zopf:"\uD835\uDD6B",Zopf:"\u2124",zscr:"\uD835\uDCCF",Zscr:"\uD835\uDCB5",zwj:"\u200D",zwnj:"\u200C"},l={aacute:"\xe1",Aacute:"\xc1",acirc:"\xe2",Acirc:"\xc2",acute:"\xb4",aelig:"\xe6",AElig:"\xc6",agrave:"\xe0",Agrave:"\xc0",amp:"&",AMP:"&",aring:"\xe5",Aring:"\xc5",atilde:"\xe3",Atilde:"\xc3",auml:"\xe4",Auml:"\xc4",brvbar:"\xa6",ccedil:"\xe7",Ccedil:"\xc7",cedil:"\xb8",cent:"\xa2",copy:"\xa9",COPY:"\xa9",curren:"\xa4",deg:"\xb0",divide:"\xf7",eacute:"\xe9",Eacute:"\xc9",ecirc:"\xea",Ecirc:"\xca",egrave:"\xe8",Egrave:"\xc8",eth:"\xf0",ETH:"\xd0",euml:"\xeb",Euml:"\xcb",frac12:"\xbd",frac14:"\xbc",frac34:"\xbe",gt:">",GT:">",iacute:"\xed",Iacute:"\xcd",icirc:"\xee",Icirc:"\xce",iexcl:"\xa1",igrave:"\xec",Igrave:"\xcc",iquest:"\xbf",iuml:"\xef",Iuml:"\xcf",laquo:"\xab",lt:"<",LT:"<",macr:"\xaf",micro:"\xb5",middot:"\xb7",nbsp:"\xa0",not:"\xac",ntilde:"\xf1",Ntilde:"\xd1",oacute:"\xf3",Oacute:"\xd3",ocirc:"\xf4",Ocirc:"\xd4",ograve:"\xf2",Ograve:"\xd2",ordf:"\xaa",ordm:"\xba",oslash:"\xf8",Oslash:"\xd8",otilde:"\xf5",Otilde:"\xd5",ouml:"\xf6",Ouml:"\xd6",para:"\xb6",plusmn:"\xb1",pound:"\xa3",quot:'"',QUOT:'"',raquo:"\xbb",reg:"\xae",REG:"\xae",sect:"\xa7",shy:"\xad",sup1:"\xb9",sup2:"\xb2",sup3:"\xb3",szlig:"\xdf",thorn:"\xfe",THORN:"\xde",times:"\xd7",uacute:"\xfa",Uacute:"\xda",ucirc:"\xfb",Ucirc:"\xdb",ugrave:"\xf9",Ugrave:"\xd9",uml:"\xa8",uuml:"\xfc",Uuml:"\xdc",yacute:"\xfd",Yacute:"\xdd",yen:"\xa5",yuml:"\xff"},m={"0":"\uFFFD","128":"\u20AC","130":"\u201A","131":"\u0192","132":"\u201E","133":"\u2026","134":"\u2020","135":"\u2021","136":"\u02C6","137":"\u2030","138":"\u0160","139":"\u2039","140":"\u0152","142":"\u017D","145":"\u2018","146":"\u2019","147":"\u201C","148":"\u201D","149":"\u2022","150":"\u2013","151":"\u2014","152":"\u02DC","153":"\u2122","154":"\u0161","155":"\u203A","156":"\u0153","158":"\u017E","159":"\u0178"},n=[1,2,3,4,5,6,7,8,11,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,155,156,157,158,159,64976,64977,64978,64979,64980,64981,64982,64983,64984,64985,64986,64987,64988,64989,64990,64991,64992,64993,64994,64995,64996,64997,64998,64999,65e3,65001,65002,65003,65004,65005,65006,65007,65534,65535,131070,131071,196606,196607,262142,262143,327678,327679,393214,393215,458750,458751,524286,524287,589822,589823,655358,655359,720894,720895,786430,786431,851966,851967,917502,917503,983038,983039,1048574,1048575,1114110,1114111],o=String.fromCharCode,p={}.hasOwnProperty,h=function(a,b){return p.call(a,b)},q=function(a,c){for(var b=-1,d=a.length;++b<d;)if(a[b]==c)return!0;return!1},r=function(b,c){if(!b)return c;var a,d={};for(a in c)d[a]=h(b,a)?b[a]:c[a];return d},s=function(a,b){var c="";return a>=55296&&a<=57343||a>1114111?(b&&t("character reference outside the permissible Unicode range"),"\uFFFD"):h(m,a)?(b&&t("disallowed character reference"),m[a]):(b&&q(n,a)&&t("disallowed character reference"),a>65535&&(a-=65536,c+=o(a>>>10&1023|55296),a=56320|1023&a),c+=o(a))},t=function(a){throw Error("Parse error: "+a)},g=function(a,b){var c=(b=r(b,g.options)).strict;return c&&i.test(a)&&t("malformed character reference"),a.replace(j,function(g,h,i,p,j,q,m,r,u){var a,d,n,o,e,f;return h?k[e=h]:i?(e=i,(f=p)&&b.isAttributeValue)?(c&&"="==f&&t("`&` did not start a character reference"),g):(c&&t("named character reference was not terminated by a semicolon"),l[e]+(f||"")):j?(n=j,d=q,c&&!d&&t("character reference was not terminated by a semicolon"),a=parseInt(n,10),s(a,c)):m?(o=m,d=r,c&&!d&&t("character reference was not terminated by a semicolon"),a=parseInt(o,16),s(a,c)):(c&&t("named character reference was not terminated by a semicolon"),g)})};g.options={isAttributeValue:!1,strict:!1};var b={version:"1.2.0",decode:g};if("function"==typeof define&&"object"==typeof define.amd&&define.amd)define(function(){return b});else if(c&&!c.nodeType){if(f)f.exports=b;else for(var d in b)h(b,d)&&(c[d]=b[d])}else e.he=b}
Decode(document);

					/*amb epikriisi näita kõik lingi script:ALGUS*/
					$(document).ready(function() {
						$('#show-all-hidden-link').on( "click", function(){
								$text = $('#show-all-hidden-link b').attr('status_text').split(';');
								if($('#show-all-hidden-link b').text() == $text[0]){
									$('#show-all-hidden-link b').text($text[1]);
									$( "#print-version-all" ).removeClass( "hide-in-browser");
									$( ".show-in-print" ).css( "display", "block" );
									
									$( ".show-cell-in-print" ).css( "display", "table-cell" );
									$('.regular-checkbox').attr('checked' , true);
									$( ".toggle-link" ).each(function( index ) {
									  $text = $(this).attr('status_text').split(';');
									  $(this).text($text[1]);
									});
									$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'table-cell');
									$('#analysis-table-container').css('width', '525px');
									$('#analysis-table-container').css('margin-left', '500px');	
									ajust_table_cells();	
									show_find();
								
								}else{
								$('#show-all-hidden-link b').text($text[0]);
									$( "#print-version-all" ).addClass( "hide-in-browser");
									$( ".show-in-print" ).css( "display", "none" );
									$( ".show-cell-in-print" ).css( "display", "none" );
									$('.regular-checkbox').attr('checked' , false);
									
									$( ".toggle-link" ).each(function( index ) {
									  $text = $(this).attr('status_text').split(';');
									  $(this).text($text[0]);
									});
									$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'none');
									$('#analysis-table-container').css('width', '698px');
									$('#analysis-table-container').css('margin-left', '327px');
									ajust_table_cells();
									hide_find();
								}
								
						});							
					});					
					/*amb epikriisi näita kõik lingi script:LÕPP*/
					
					/*Analüüsi tabeli skript:ALGUS*/
					function ajust_table_cells(){
					//td height
					$('#analysis-table tr').each(function(){
							var row_height = $( this ).height();
							var section_height = 0;
							for (i = 2; i < 5; i++) { 
								if(section_height < $( this ).children('td:nth-child('+i+')').children('section').height()){
									section_height = $( this ).children('td:nth-child('+i+')').children('section').height();
								}			
							}
							if(section_height+9 > row_height){
								$(this).children('td').height(section_height+10);
								$(this).children('td:nth-child(1)').height(section_height);
							}else{

								$( this).children('td:nth-child(n+5)').height(row_height-1);			
								$( this).children('td:nth-child(1)').height(row_height-11);			
								$( this).children('td:nth-child(2)').height(row_height-6);			
								$( this).children('td:nth-child(3)').height(row_height-6);			
								$( this).children('td:nth-child(4)').height(row_height-6);					
							}
						});	
					}

					function toggle_ref(){
						$text = $('#show-ref-link b').attr('status_text').split(';');
						if($('#show-ref-link b').text() == $text[0]){
							$('#show-ref-link b').text($text[1]);
							$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'table-cell');
							$('#analysis-table-container').css('width', '525px');
							$('#analysis-table-container').css('margin-left', '500px');	
							ajust_table_cells();
								
						}else{
							$('#show-ref-link b').text($text[0]);
							$('#analysis-table td:nth-child(4),#analysis-table th:nth-child(4)').css('display', 'none');
							$('#analysis-table-container').css('width', '698px');
							$('#analysis-table-container').css('margin-left', '327px');
							ajust_table_cells();
						}

					}

					function generate_table_ids(){
						var count=1;
						
						$('#analysis-table tbody tr').each(function(){
							$('#analysis-table tbody tr:nth-child('+count+') td input').attr('id', 'check-analysis-row-'+count);
							$('#analysis-table tbody tr:nth-child('+count+') td label').attr('for', 'check-analysis-row-'+count);
							count++;
						});
						var count=1;
						
						$('#analysis-table tbody tr:first-child td').each(function(){
							if(count > 4){
								$('#analysis-table  tr td:nth-child('+count+') input').attr('id', 'check-analysis-col-'+count);
								$('#analysis-table  tr td:nth-child('+count+') label').attr('for', 'check-analysis-col-'+count);		
							}
						count++;
						});	
					}

					$(document).ready(function() {
						generate_table_ids();
						$('.analysis-checkbox').attr('checked', true);
						$('.sample').floatingScrollbar();
						$('#analysis-table tbody td:nth-child(n + 2)').addClass( "show-col-in-print" );
						$('#analysis-table thead th:nth-child(n + 2)').addClass( "show-col-in-print" );
						$('#analysis-table tbody tr').addClass( "show-row-in-print" );

						
						ajust_table_cells();
						//referents väärtus ja ühik
						$('#show-ref-link').on( "click", function(){
							toggle_ref();
						});	
						
						$('#check-analysis-all-col').change(function(){	
							if(this.checked){
								$('#analysis-table thead tr:nth-child(1) td:nth-child(n+5) input').attr('checked', true);
								$('#analysis-table tbody td:nth-child(n+5),#analysis-table th:nth-child(n+5)').addClass( "show-col-in-print" );
								$('#analysis-table tbody td:nth-child(n+5),#analysis-table th:nth-child(n+5)').removeClass( "hide-col-in-print" );
							}
							if(!this.checked){
								$('#analysis-table thead tr:nth-child(1) td:nth-child(n+5) input').attr('checked', false);
								$('#analysis-table tbody  td:nth-child(n+5),#analysis-table th:nth-child(n+5)').removeClass( "show-col-in-print" );
								$('#analysis-table tbody  td:nth-child(n+5),#analysis-table th:nth-child(n+5)').addClass( "hide-col-in-print" );
							}		
						});
						$('#check-analysis-all-row').change(function(){
							if(this.checked){
								$('#analysis-table tbody tr:nth-child(n) td input').attr('checked', true);
								$('#analysis-table tbody tr').addClass( "show-row-in-print" );
								$('#analysis-table tbody tr').removeClass( "hide-row-in-print" );
							}
							if(!this.checked){
								$('#analysis-table tbody tr:nth-child(n) td input').attr('checked', false);
								$('#analysis-table tbody tr').removeClass( "show-row-in-print" );
								$('#analysis-table tbody tr').addClass( "hide-row-in-print" );
							}	
						});
						
						$('.analysis-row-checkbox').change(function(){
							var parts = this.id.split("-");
							var numb = parseInt(parts[3]);
							if(this.checked){			
								$('#analysis-table tbody tr:nth-child('+numb+')').addClass( "show-row-in-print" );
								$('#analysis-table tbody tr:nth-child('+numb+')').removeClass( "hide-row-in-print" );
							}
							if(!this.checked){	
								$('#analysis-table tbody tr:nth-child('+numb+')').removeClass( "show-row-in-print" );	
								$('#analysis-table tbody tr:nth-child('+numb+')').addClass( "hide-row-in-print" );	
							}	
						});	
						$('.analysis-col-checkbox').change(function(){
							var parts = this.id.split("-");
							var numb = parseInt(parts[3]);
							if(this.checked){
								$('#analysis-table td:nth-child('+numb+')').addClass( "show-col-in-print" );	
								$('#analysis-table th:nth-child('+numb+')').addClass( "show-col-in-print" );	
								$('#analysis-table td:nth-child('+numb+')').removeClass( "hide-col-in-print" );	
								$('#analysis-table th:nth-child('+numb+')').removeClass( "hide-col-in-print" );	
							}
							if(!this.checked){
								$('#analysis-table td:nth-child('+numb+')').removeClass( "show-col-in-print" );
								$('#analysis-table th:nth-child('+numb+')').removeClass( "show-col-in-print" );
								$('#analysis-table td:nth-child('+numb+')').addClass( "hide-col-in-print" );
								$('#analysis-table th:nth-child('+numb+')').addClass( "hide-col-in-print" );
							}	
						});	
					});
					/*Analüüsi tabeli skript:LÕPP*/
					
								
					/*checkboxi skript:ALGUS*/
					
					$(document).ready(function() {
						$('.regular-checkbox').attr('checked', false);
						
						$('.regular-checkbox').change(function() {
							var parts = this.id.split("-");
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
						$('#header-table').css('display', 'none');
						

						$('#header-table-link').on( "click", function(){
							if($('#header-table').css('display') == 'block'){
								$('#header-table').css('display', 'none');
								$text = $(this).attr('status_text').split(';');
								$('#header-table-link').text($text[0]);
							}else{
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
								
								if($(this).text() == $text[0]){
									$(this).text($text[1]);
									$('.'+$block_name+'-checkbox').attr('checked' , true);
									$('.'+$block_name+'-openable').css('display' , 'block');
									
								}else{
									$(this).text($text[0]);
									$('.'+$block_name+'-checkbox').attr('checked' , false);
									$('.'+$block_name+'-openable').css('display' , 'none');
								}
						});						
					});					
					/*Listi lingi skript:LÕPP*/

					/*prindi skript:ALGUS*/
					$(document).keyup(function(e) {
					  if (e.keyCode == 27) { 
						$('#print-select').hide();
					  }   // esc
					});

					/*printimise valikud*/
					function checkOptions(opt) {
						if(opt == 'all'){
							if($('#print-'+opt).is(':checked')){
								$('.print-checkbox').attr('checked', true);
								$('#print-version-all').addClass("show-version");
								$('#print-version-part').removeClass("show-version");
								$('.data-block').removeClass('hide-block-in-print');
								$('.print-toggle').removeClass('hide-block-in-print');
							}else{
								$('.print-checkbox').attr('checked', false);
								$('#print-version-all').removeClass("show-version");
								$('#print-version-part').addClass("show-version");
								//$('.data-block').addClass('hide-block-in-print');
								$('.print-toggle').addClass('hide-block-in-print');
							}
						}else{
							$('#print-all').attr ( "checked" , false );
							//$('.print-toggle').addClass('hide-block-in-print');
							$('#print-version-all').addClass('hide-block-in-print');
							$('#print-version-all').removeClass("show-version");
							$('#print-version-part').addClass("show-version");
							if($('#print-'+opt).is(':checked')){
								$('#'+opt+'-block').removeClass('hide-block-in-print');	
							}else{
								$('#'+opt+'-block').addClass('hide-block-in-print');
							}
						}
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
						$('.print-checkbox').attr('checked', true);
					});

					/*prindi skript:LÕPP*/
					
					/*objektiivse leiu tabeli skript:ALGNUS*/
					function show_find($block_name){
						$block_name = ($block_name == undefined) ? '' : '-'+$block_name;
						$('.leid-checkbox'+$block_name).attr('checked' , true);
						$('.finding-openable'+$block_name).removeClass( 'obj-finding' );
						$('.table-cell-cover'+$block_name).css('display' , 'none');
					}

					function hide_find($block_name){
						$block_name = ($block_name == undefined) ? '' : '-'+$block_name;
						$('.leid-checkbox'+$block_name).attr('checked' , false);
						$('.finding-openable'+$block_name).addClass( 'obj-finding' );
						$('.table-cell-cover'+$block_name).css('display' , 'block');	
					}

					$(document).ready(function() {
						$('.leid-checkbox').attr('checked', false);
						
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
									show_find($block_name);
								}else{
									$(this).text($text[0]);
									hide_find($block_name);
								}
						});		
					});					
					/*objektiivse leiu tabeli skript:LÕPP*/
					
/* render v1 */

(function ($)
{
	Render = function()
	{
		var idIndex = 0;
		
        var render = function($element)
		{
            var data = { $root: $element };
			
			if ($element.data('bind:html') != undefined)
				$element.html($element.data('bind:html'));
			else
				$element.data('bind:html', $element.html());
			
            bind($element, data);

            $element.find('> *').each(function()
            {
                var $t = $(this);

                if ($t.attr('render-each') != undefined)
                    render($t, data);
            });
        };

        var newData = function(data)
        {
            var result = {};

            for (var key in data)
                result[key] = data[key];

            return result;
        };
		
        var bind = function($element, data)
        {
            if ($element.attr('render-each') != undefined)
            {
				$element.data('render-each', $element.attr('render-each'));
				$element.removeAttr('render-each');
				
                var command = $element.data('render-each').split(' in ');
                var properties = '';
				
                for (key in data)
                    properties += 'var {0} = {1}; '.format(key, 'this.' + key);
				
                var context = undefined;
				
				try
				{
					context = new Function('{0}; return {1};'.format(properties, command[1])).call(data);
				}
				catch(ex)
				{
					console.error(ex);
					console.log('{0}; return {1};'.format(properties, command[1]));
					console.log(data);
					console.log('UI Databinding error');
				}
				
				$element.data('bind:each:item:template', $element.html());
				$element.empty();
				
                if (context == undefined)
                    return;
				
				for (var key in context)
				{
                    if (!isNaN(key))
                    {
                        var itemData = newData(data);
						
                        itemData[command[0]] = context[key];
						
                        var $template = $($element.data('bind:each:item:template'));
						
                        $template.each(function()
                        {
                            var $t = $(this);

                            if ($t[0].nodeName != '#text')
                            {
                                $t.data('bind:each:item:key', key);
                                $t.data('bind:context', itemData);

			                    $element.append($t);
                                bind($t, itemData);
                            }
                        });
                    }
				}
				
				idIndex++;
				$element.data('bind:each:alias', 'A' + idIndex);
            }
            else
            {
				if ($element.attr('render-attr') != undefined)
				{
					var variables = '';
					
					for (key in data)
						variables += 'var {0} = {1}; '.format(key, 'this.' + key);
					
					var bindData = $element.attr('render-attr').toBindData();
					
					for (var index in bindData)
						for (key in bindData[index])
							setBind($element, data, key, bindData[index][key]);
					
					$element.data('render-attr', $element.attr('render-attr'));
					$element.removeAttr('render-attr');
					$element.data('bind:context', data);
					
					$element.on('refresh', function()
					{
						for (var index in bindData)
							for (key in bindData[index])
								setBind($element, data, key, bindData[index][key]);
					});
					
					//childs
					
					$element.find('> *').each(function()
					{
						bind($(this), data);
					});
				}
				
				if ($element.attr('render-if') != undefined)
				{
					var value = check($element, data, $element.attr('render-if'));
					
					if (!value)
					{
						$element.remove();
						return;
					}
					
					$element.data('render-if', $element.attr('render-attr'));
					$element.removeAttr('render-if');
					//$element.data('bind:context', data);
					
					/*$element.on('refresh', function()
					{
						for (var index in bindData)
							for (key in bindData[index])
								setBind($element, data, key, bindData[index][key]);
					});*/
					
					//childs
					
					/*$element.find('> *').each(function()
					{
						bind($(this), data);
					});*/
				}
			
				$($element[0].attributes).each(function()
				{
				    var fields = this.nodeValue.match(/\{([\s\S]*?)\}/gi);
				
					if (fields != undefined)
					{
						for (var index = 0; index < fields.length; index++)
						{
							var field = fields[index].substring(1, fields[index].length - 1);
							var variables = '';

							for (key in data)
								variables += 'var {0} = {1}; '.format(key, 'this.' + key);

							var value = undefined;
							
							try
							{
								value = new Function('{0}; return {1};'.format(variables, field)).call(data);
							}
							catch(ex)
							{
								console.error(ex);
								console.log('{0}; return {1};'.format(variables, field));
								console.log(data);
								console.log('UI Databinding error');
							}
							
							this.nodeValue = this.nodeValue.replace('\{' + field + '\}', value);
						}
					}
				});

				$element.contents().each(function()
                {
                    var $t = $(this);
					
					if ($t[0].nodeName == '#text')
					{
					    var fields = this.nodeValue.match(/\{([\s\S]*?)\}/gi);
						
						if (fields != undefined)
						{
							for (var index = 0; index < fields.length; index++)
							{
								var field = fields[index].substring(1, fields[index].length - 1);
								var variables = '';

								for (key in data)
									variables += 'var {0} = {1}; '.format(key, 'this.' + key);

								var value = undefined;
								
								try
								{
									value = new Function('{0}; return {1};'.format(variables, field)).call(data);
								}
								catch(ex)
								{
									console.error(ex);
									console.log('{0}; return {1};'.format(variables, field));
									console.log(data);
									console.log('UI Databinding error');
								}
								
								this.nodeValue = this.nodeValue.replace('\{' + field + '\}', value);
							}
						}
					}
                });
				
                $element.find('> *').each(function()
                {
                    bind($(this), data);
                });
            }
        };
		
		var setBind = function($element, data, key, bind)
		{
			var variables = '';
			
			for (key2 in data)
				variables += 'var {0} = {1}; '.format(key2, 'this.' + key2);
			
			var value = undefined;
			
			try
			{
				value = new Function('{0}; return {1};'.format(variables, bind)).call(data);
			}
			catch(ex)
			{
				console.error(ex);
				console.log('{0}; return {1};'.format(variables, bind));
				console.log(data);
				console.log('UI Databinding error');
			}
			
			setValue($element, key, value);
		};
		
		var check = function($element, data, expression)
		{
			var variables = '';
			
			for (key2 in data)
				variables += 'var {0} = {1}; '.format(key2, 'this.' + key2);
			
			var value = undefined;
			
			try
			{
				value = new Function('{0}; return {1};'.format(variables, expression)).call(data);
			}
			catch(ex)
			{
				console.error(ex);
				console.log('{0}; return {1};'.format(variables, expression));
				console.log(data);
				console.log('UI Databinding error');
			}
			
			return value;
		};
		
		var setValue = function($element, key, value)
        {
			if (key == 'text')
				$element.text(value);
			else if (key == 'value')
				$element.val(value);
			else
				$element.attr(key, value);
		};

        var getContext = function($element)
        {
        	var $x = $element;
			
			while ($x)
			{
				if ($x[0].nodeName == 'BODY')
					return {};
				
				else if ($x.data('bind:context') == undefined)
					$x = $x.parent();
				
				else
					break;
			}
			
			return $x.data('bind:context');
        };
        
        var refresh = function($element)
        {
        	var $x = $element;
			
        	$x.each(function()
        	{
        	    var $t = $(this);

        	    if ($t.data('bind:context') != undefined)
        	        $t.trigger('refresh');

        	    $t.find('> *').each(function ()
        	    {
        	        refresh($(this));
                });
        	});
			
			return $x.data('bind:context');
        };
		
        return {
            render: function($element)
            {
                render($element);
            },
            getContext: function($element)
            {
            	return getContext($element);
            },
            refresh: function ($element)
            {
                return refresh($element);
            }
        };
	}();
})(jQuery);

String.prototype.format = function()
{ 
	var args = arguments;

	return this.replace(/{(\d+)}/g, function(match, number)
	{
		return typeof args[number] != 'undefined' ? args[number] : '';
	});
};

if (typeof String.prototype.startsWith != 'function')
{
	String.prototype.startsWith = function(str)
	{
		return this.indexOf(str) == 0;
	};
};

String.prototype.split2 = function(delimiter)
{
	var result = [];
	var tmp = '';
	var findEnd = [];
	
	for (var i = 0; i < this.length; i++)
	{
	    var ch = this[i];
	    
		if (findEnd.length > 0 && ch == findEnd[0])
		{
			if (delimiter == findEnd[0])
			{
				findEnd.shift();
				result.push(tmp.trim());
				tmp = '';
			}
			else
			{
				findEnd.shift();
				tmp += ch;
			}
			
			continue;
		}
		
		else if (ch == '(' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift(')');
		
		else if (ch == '{' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift('}');
		
		else if (ch == '[' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift(']');
		
		else if (ch == '"' && findEnd[0] != '\'')
			findEnd.unshift('"');
		
		else if (ch == '\'' && findEnd[0] != '"')
			findEnd.unshift('\'');
		
		else if (ch == '?' && findEnd[0] != ',' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift(',');
		
		else if (findEnd.length == 0 && ch == delimiter)
		{
			result.push(tmp.trim());
			tmp = '';
			continue;
		}
		
		tmp += ch;
	}
	
	result.push(tmp.trim());
	
	return result;
};

String.prototype.toBindData = function()
{
	var result = [];
	var tmp = this.split2(',');
	
	for (key in tmp)
	{
		var tmp2 = tmp[key].split2(':');
		var obj = {};
		obj[tmp2[0]] = tmp2[1];
		result.push(obj);
	}
	
	return result;
};

/* extends v1 */

(function($)
{
	$.fn.findBy = function()
	{
		for (var i = 0; i < arguments.length; i++)
		{
			var $e = $(this);
			var path2 = arguments[i].removeStart('/').split2('/');
			var findPath = extractFindPath(path2[0]);
			var filterPath = extractFilterPath(path2[0]);
			var nextPath = arguments[i].removeStart('/').substring(path2[0].length);
			
			if (findPath.startsWith('@'))
				return $e;
			
			if (findPath != '')
			    $e = $e.find((arguments[i].startsWith('//') ? '' : '> ') + findPath.replace(':', '\\:'));
			
			if (filterPath != '' && !isExpression(filterPath))
				$e = $e.filter(function() { return $(this).findBy(filterPath).length > 0; });
			else if (filterPath != '' && isExpression(filterPath))
			    $e = filter($e, filterPath);
			
			if (isExpression(findPath))
				$e = filter($e, findPath);
			
			else if (isExpression(nextPath))
				$e = filter($e, nextPath);
			
			/*else if (isExpression(filterPath))
				$e = filter($e, filterPath);*/
				
			else if (nextPath != '')
				$e = $e.findBy(nextPath);
			
			if ($e.length > 0)
				return $e;
		}
		
		return $('');
	};
})(jQuery);

(function($)
{
	$.fn.valueBy = function()
	{
		for (var i = 0; i < arguments.length; i++)
		{
			var $e = $(this).findBy(arguments[i]);
			var paths = arguments[i].split2('/');
			
			for (var i2 = 0; i2 < $e.length; i2++)
			{
			     var $t = $($e[i2]);
			     
			     if (paths[paths.length - 1].startsWith('@'))
			     {
			         if ($t.hasAttr(paths[paths.length - 1].removeStart('@')))
			             return $t.attr(paths[paths.length - 1].removeStart('@'));
			     }
			     else
			     {
		              return $t.text();
		         }
			};
		}
		
		return '';
	};
})(jQuery);

(function($)
{
	$.fn.valueListBy = function()
	{
		var result = [];
		
		for (var i = 0; i < arguments.length; i++)
		{
			var $e = $(this).findBy(arguments[i]);
			var paths = arguments[i].split2('/');
			
			$e.each(function()
			{
				var $t = $(this);
				result.push(paths[paths.length - 1].startsWith('@') ? ($t.hasAttr(paths[paths.length - 1].removeStart('@')) ? $t.attr(paths[paths.length - 1].removeStart('@')) : '') : $t.text());
			});
		}
		
		return result;
	};
})(jQuery);

(function($)
{
	$.fn.filterBy = function(path)
	{
		return $(this).filter(function() { return $(this).exists(path); });
	};
})(jQuery);

(function($)
{
	$.fn.exists = function(path)
	{
		var $element = $(this).findBy(path);
		var path2 = path.removeStart('/').split2('/');
		var lastPath = path2[path2.length - 1];
		var attr = lastPath.startsWith('@') ? lastPath.removeStart('@') : '';
		
		return $element.length > 0 && (attr != '' && !isExpression(lastPath) ? $element.hasAttr(attr) : true);
	};
})(jQuery);

function extractFindPath(path)
{
	return path.match(/(?:(?!\[).)*/) != null ? path.match(/(?:(?!\[).)*/)[0] : '';
}

function extractFilterPath(path)
{
	return path.match(/\[([^}]+)\]/) != null ? path.match(/\[([^}]+)\]/).pop() : '';
}

function isExpression(path)
{
	var x = extractFindPath(path.removeStart('/').split2('/')[0]);
	return x.indexOf('!=') != -1 || x.indexOf('=') != -1 || x.startsWith('not(') || x.startsWith('starts-with(');
}

function filter($e, path)
{
	var _$e = $e;
	
	if (extractFindPath(path.removeStart('/').split2('/')[0]).indexOf(' and ') != -1)
	{
	   var exprs = path.split(' and ');
	   
	   for (i = 0; i < exprs.length; i++)
		  _$e = _$e.filter(function() { return filter($(this), exprs[i]).length > 0; });
	}
	else if (path.startsWith('not('))
	{
		_$e = $e.filter(function() { return !$(this).exists(path.substring(4, path.length - 1)); });
	}
	else if (path.startsWith('starts-with('))
	{
	   var params = path.substring(12, path.length - 1).split(',');
	   var _path = params[0].trim();
	   var value = params[1].trim().substring(1, params[1].trim().length - 1);
		_$e = $e.filter(function() { return $(this).valueBy(_path).startsWith(value); });
	}
	else if (extractFindPath(path.removeStart('/').split2('/')[0]).indexOf('!=') != -1)
	{
		_$e = $e.filter(function()
		{
			var x = path.removeStart('/').split2('!');
		
			if (x[0].startsWith('@'))
				return $(this).attr(x[0].removeStart('@')) != x[1].substring(2, x[1].length - 1);
			else
				return $(this).find(x[0]).text() != x[1].substring(2, x[1].length - 1);
		});
	}
	else if (extractFindPath(path.removeStart('/').split2('/')[0]).indexOf('=') != -1)
	{
		_$e = $e.filter(function()
		{
			var x = path.removeStart('/').split2('=');
		
			if (x[0].startsWith('@'))
				return $(this).attr(x[0].removeStart('@')) == x[1].substring(1, x[1].length - 1);
			else
				return $(this).find(x[0]).text() == x[1].substring(1, x[1].length - 1);
		});
	}
	
	return _$e;
}

(function($)
{
	$.fn.hasAttr = function(name)
	{
		return $(this).length > 0 && $(this)[0].hasAttribute(name);
	};
})(jQuery);

function valuesIf()
{
	var result = '';
	
	for (var i = 0; i < arguments.length; i++)
		if (i % 2 == 0)
			if (arguments[i])
				result += (result != '' ? ' ' : '') + arguments[i + 1];
	
	return result;
}

if (typeof String.prototype.startsWith != 'function')
{
	String.prototype.startsWith = function(str) { return this.indexOf(str) == 0; };
}

if (!String.prototype.removeStart)
{
    String.prototype.removeStart = function(str)
    {
    	var result = this;
    	
    	while (result.startsWith(str))
			result = result.substr(result.indexOf(str) + str.length);
    	
    	return result;
    };
}

if (!String.prototype.findUntil)
{
    String.prototype.findUntil = function(str)
    {
    	return this.split2(str)[0];
    };
}

if (!String.prototype.removeUntil)
{
    String.prototype.removeUntil = function(str)
    {
    	return this.indexOf(str) == -1 ? '' : this.substr(this.split2(str)[0].length + str.length);
    };
}

String.prototype.format = function()
{ 
  var args = arguments; 
  return this.replace(/{(\d+)}/g, function(match, number) {
    return typeof args[number] != 'undefined'
      ? args[number]
      : ''
    ;
  });
};

if (!Array.prototype.includes)
{
	Object.defineProperty(Array.prototype, 'includes',
	{
	    enumerable: false,
	    value: function(value) { return this.some(function(item) { if (item == value) return true; }); }
	});
}

String.prototype.split2 = function(delimiter)
{
	var result = [];
	var tmp = '';
	var findEnd = [];
	
	for (var i = 0; i < this.length; i++)
	{
	    var ch = this[i];
	    
		if (findEnd.length > 0 && ch == findEnd[0])
		{
			if (delimiter == findEnd[0])
			{
				findEnd.shift();
				result.push(tmp.trim());
				tmp = '';
			}
			else
			{
				findEnd.shift();
				tmp += ch;
			}
			
			continue;
		}
		
		else if (ch == '(' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift(')');
		
		else if (ch == '{' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift('}');
		
		else if (ch == '[' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift(']');
		
		else if (ch == '"' && findEnd[0] != '\'')
			findEnd.unshift('"');
		
		else if (ch == '\'' && findEnd[0] != '"')
			findEnd.unshift('\'');
		
		else if (ch == '?' && findEnd[0] != ',' && findEnd[0] != '"' && findEnd[0] != '\'')
			findEnd.unshift(',');
		
		else if (findEnd.length == 0 && ch == delimiter)
		{
			result.push(tmp.trim());
			tmp = '';
			continue;
		}
		
		tmp += ch;
	}
	
	result.push(tmp.trim());
	
	return result;
};

(function($) {
	Convert = function()
	{
		var dateToString = function(date, format)
		{
			var toString = function(date, format)
			{
				if (format == 'yyyy')
					return date.getFullYear().toString();
				
				else if (format == 'MM')
					return ((date.getMonth() + 1).toString().length == 1 ? '0' : '') + (date.getMonth() + 1).toString();
				
				else if (format == 'dd')
					return (date.getDate().toString().length == 1 ? '0' : '') + date.getDate().toString();
				
				else if (format == 'hh')
					return (date.getHours().toString().length == 1 ? '0' : '') + date.getHours().toString();
				
				else if (format == 'mm')
					return (date.getMinutes().toString().length == 1 ? '0' : '') + date.getMinutes().toString();
				
				else if (format == 'ss')
					return (date.getSeconds().toString().length == 1 ? '0' : '') + date.getSeconds().toString();
				
				else if (format == 'SSS')
					return (date.getMilliseconds().toString().length == 1 ? '0' : '') + date.getMilliseconds().toString();
			};
			
			if (date == undefined || date == '')
				return '';
			
			if (format == undefined || format == '')
				return '';
			
			var result = '';
			var currentFormat = '';
			
			for (var i = 0; i < format.length; i++)
			{
				if (currentFormat == '' || currentFormat[0] == format[i])
				{
					currentFormat += format[i];
				}
				else
				{
					result += toString(date, currentFormat);
					
					currentFormat = '';
					
					if (format[i] != '.' && format[i] != ' ' && format[i] != ':')
						currentFormat = format[i];
					else
					   result += format[i];
				}
			}
			
			result += toString(date, currentFormat);
	    	
	    	return result;
		};
		
		var stringToDate = function(value, format)
		{
			var year = 0;
			var month = 0;
			var day = 0;
			var hour = 0;
			var minute = 0;
			var second = 0;
			var millis = 0;
			
			var add = function(value, format)
			{
				if (format == 'yyyy')
					year = Number(value);
				
				else if (format == 'MM')
					month = Number(value) - 1;
				
				else if (format == 'dd')
					day = Number(value);
				
				else if (format == 'hh')
					hour = Number(value);
				
				else if (format == 'mm')
					minute = Number(value);
				
				else if (format == 'ss')
					second = Number(value);
				
				else if (format == 'SSS')
					millis = Number(value);
			};
			
			if (value == undefined || value == '')
				return '';
			
			if (format == undefined || format == '')
				return '';
			
			var currentFormat = '';
			var currentValue = '';
			
			for (var i = 0; i < format.length; i++)
			{
				if (currentFormat == '' || currentFormat[0] == format[i])
				{
					currentFormat += format[i];
					currentValue += value[i];
				}
				else
				{
					add(currentValue, currentFormat);
					currentFormat = format[i];
					currentValue = value[i];
				}
			}
			
			add(currentValue, currentFormat);
	    	
	    	return new Date(year, month, day, hour, minute, second, millis);
		};
		
		var dateFormat = function(value, format1, format2)
		{
			return dateToString(stringToDate(value, format1), format2);
		};
		
		return {
			format: function(value, format1, format2)
			{
				return dateToString(stringToDate(value, format1), format2);
			}
		};
	}();
})(jQuery);

/* analyses */

(function($) {
	Analyses = function()
	{
		var $xml = null;
		var $analyses = null;
		var analysesByGroup = {};
		var analyseGroupList = [];
		var STATUS_TEXT = { aborted: 'katkestatud', active: 'tellitud', nullified: 'tühistatud' };
		var activeAnalyse = undefined;
		var isIE11 = !!window.MSInputMethodContext && !!document.documentMode;
		var isFirefox = navigator.userAgent.toLowerCase().indexOf('firefox') > -1;
		var isChrome = navigator.userAgent.toLowerCase().indexOf('chrome') > -1;
		var isEdge = navigator.userAgent.toLowerCase().indexOf('edge') > -1;

		function init()
		{
			var xmlContent = $('div#xml').html().replace(/&nbsp;/g, '').replace(/<ns:/g, '<').replace(/<\/ns:/g, '<\/');
			var startIndex = isFirefox ? 7 : 4;
			var endIndex = xmlContent.length - (isFirefox ? 6 : 3);
			
			var xmlToBeParsed = '<ClinicalDocument xmlns:ns="urn:hl7-org:v3" xmlns:mif="urn:hl7-org:v3/mif" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ext="urn:hl7-EE-DL-Ext:v1">' + xmlContent.substring(startIndex, endIndex) + '</ClinicalDocument>';
			try {
				$xml = $($.parseXML(xmlToBeParsed));
			} catch (error) {
				xmlToBeParsed = replaceNonValidXmlChar(xmlToBeParsed);
				$xml = $($.parseXML(xmlToBeParsed));
			}

			$analyses = $xml.findBy('//section[code/@code="ANA"]/entry/procedure');
			
			$analyses.each(function()
			{
				var $t = $(this);
				
				var id1List = $t.valueListBy('specimen/ext:productOf/ext:process/ext:effectiveTime/@value', 'effectiveTime/@value', 'entryRelationship/*/effectiveTime/@value', 'entryRelationship/*/entryRelationship/*/effectiveTime/@value');
				var id1 = id1List.length > 0 ? id1List.reverse()[0].substring(0, 8) : '';
				var id2 = $t.valueBy('ext:specimen/ext:specimenNatural/ext:code/@code');
				var id3 = $t.valueBy('reference/externalDocument/id/@extension');
				var id = '{0};{1};{2};'.format(id1, id2, id3);
				
				if (analysesByGroup[id] == null)
					analysesByGroup[id] = [];
				
				analysesByGroup[id].push(new AnalyseLevel1($t));
			});
			
			for (key in analysesByGroup)
				analyseGroupList.push(new AnalyseGroup(analysesByGroup[key]));
			
			var sorters = { byTime : function(a, b) { return a.specimen.time.value < b.specimen.time.value ? 1 : -1; } };
			analyseGroupList.sort(sorters.byTime);
			
			Render.render($('.analyseList'));
			header();
		}

		function replaceNonValidXmlChar(nonValidXml) {
			var validXml = nonValidXml;

			validXml = validXml.replace(/\&\w+\;/g, function (htmlChar) {
				if ( htmlChar === '&lt;' || htmlChar === '&gt;' || htmlChar === '&amp;') {
					// not replacing lt and gt signs in xml, because those are needed
					return htmlChar;
				} else {
					// replace other i.e &ouml;, &otilde;
					return  document.he.decode(htmlChar);
				}
			});

			// replace invalid lesser than signs in attribute values
			while (validXml.match(/="([^"]*)<([^"]*)"/g)) {
                validXml = validXml.replace(/="([^"]*)<([^"]*)"/g, '="$1&lt;$2"');
            }

			return validXml;
		}
		
		function header()
		{
		    if (isIE11 || isChrome)
		      $('.analyse-table thead th.analyse-name').css('width', '257px');
		    
		    if (isEdge)
		      $('.analyse-table thead th.analyse-name').css('width', '256px');
		}
		
		function AnalyseGroup(analyseList)
		{
			this.analyseList = analyseList;
			
			function getTime()
			{
				var time = analyseList[0].$analyse.valueBy('ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value', 'effectiveTime/@value');
				
				if (time == '')
				{
					var timeList = analyseList[0].$analyse.valueListBy('entryRelationship/*/effectiveTime/@value');
					
					if (timeList.length > 0)
						time = timeList.reverse()[0];
				}
				
				if (time == '')
				{
					var timeList = analyseList[0].$analyse.valueListBy('entryRelationship/*/entryRelationship/*/effectiveTime/@value');
					
					if (timeList.length > 0)
						time = timeList.reverse()[0];
				}
				
				return time;
			}
			
			return {
				specimen: {
					substance: analyseList[0].$analyse.valueBy('ext:specimen/ext:specimenNatural/ext:code/@displayName').toUpperCase(),
					id: analyseList[0].$analyse.valueBy('ext:specimen/ext:id/@extension'),
					time: {
					    value: getTime(),
					    text: Convert.format(getTime(), 'yyyyMMdd', 'dd.MM.yyyy')
					},
					process: analyseList[0].$analyse.valueBy('ext:specimen/ext:productOf/ext:process/ext:targetSiteCode/@displayName'),
					adequate: analyseList[0].$analyse.valueBy('ext:specimen/ext:subjectOf1/ext:specimenObservationEvent/ext:value/@displayName'),
					remark: analyseList[0].$analyse.valueBy('ext:specimen/ext:specimenNatural/ext:desc')
				},
				analyseList: analyseList
			}
		}
		
		function AnalyseLevel1($analyse)
		{
			this.$analyse = $analyse;
			
			function findLevel2Analyses()
			{
				var result = [];
				var $subAnalyses = $analyse.findBy('entryRelationship/procedure', 'entryRelationship/observation[code/@code!="ANA"]');
				
				$subAnalyses.each(function()
				{
					result.push(new AnalyseLevel2($(this)));
				});
				
				return result;
			}
			
			function result()
			{
				var resultList = [];
				var statusCode = $analyse.valueBy('statusCode/@code');
				var $reference = $analyse.findBy('entryRelationship/observation[code/@code="ANA"]/referenceRange/observationRange/value');
				
				//
				
				if (Object.keys(STATUS_TEXT).includes(statusCode))
					return [STATUS_TEXT[statusCode]];
				
				//
				
				var $value = $analyse.findBy('entryRelationship/observation[code/@code="ANA"]/value');
				
				if ($value.length > 0)
				{
					resultList.push(
					{
						value: shortenedValue(resultValue($value), 250),
						normal: $analyse.valueBy('statusCode/@code') != 'nullified' && checkValue($analyse, $reference, $value)
					});
					
					return resultList;
				}
				
				//
				
				var $valueList = $analyse.findBy('entryRelationship/observation[code/@code="ANA"]/entryRelationship/observation/value');
				
				$valueList.each(function()
				{
					var $value2 = $(this);
					
					resultList.push(
					{
						value: shortenedValue(resultValue($value2), 250),
						normal: $analyse.valueBy('statusCode/@code') != 'nullified' && checkValue($analyse, $reference, $value2)
					});
				});
				
				return resultList;
			}
			
			function textValue()
			{
				return $analyse.valueBy('entryRelationship/observation[code/@code="ANA"]/interpretationCode/originalText', 
					'entryRelationship/observation[code/@code="ANA"]/entryRelationship/observation/interpretationCode/originalText');
			}
			function procedureText()
			{
				return $analyse.valueBy('text');
			}
			function remarkValue()
			{
				return $analyse.valueBy('entryRelationship/observation[code/@code="ANA"]/text', 
					'entryRelationship/observation[code/@code="ANA"]/entryRelationship/observation/text');
			}
			
			function referenceValue2()
			{
				var result = '';
				var $reference = $analyse.findBy('entryRelationship/observation[code/@code="ANA"]/referenceRange/observationRange', 'entryRelationship/observation[code/@code="ANA"]/entryRelationship/observation/referenceRange/observationRange');
				
				result = referenceValue($reference.findBy('value'));
				result += (result != '' ? '\n' : '') + $reference.valueBy('text');
				
				return result;
			}
			
			return {
				code: $analyse.valueBy('code/@code'),
				name: $analyse.valueBy('code/@displayName'),
				resultList: result(),
				unit: $analyse.valueBy('entryRelationship/observation[code/@code="ANA"]/value/@unit', 'entryRelationship/observation[code/@code="ANA"]/entryRelationship/observation/value/@unit'),
				reference: referenceValue2(),
				text: shortenedValue(textValue(), 250),
				remark: remarkValue(),
				analyseList: findLevel2Analyses(),
				$analyse: $analyse,
				procedureText: procedureText()
			}
		}
		
		function AnalyseLevel2($analyse)
		{
			this.$analyse = $analyse;
			
			function findLevel3Analyses()
			{
				var result = [];
				var $subAnalyses = $analyse.findBy('entryRelationship/procedure');
				
				$subAnalyses.each(function()
				{
					result.push(new AnalyseLevel3($(this)));
				});
				
				return result;
			}
			
			function result()
			{
				var resultList = [];
				var statusCode = $analyse.valueBy('statusCode/@code');
				var $reference = $analyse.findBy('entryRelationship/observation/referenceRange/observationRange/value', 'referenceRange/observationRange/value');
				
				//
				
				if (Object.keys(STATUS_TEXT).includes(statusCode))
					return [STATUS_TEXT[statusCode]];
				
				//
				
				var $valueList = $analyse.findBy('entryRelationship/observation/value');
				
				$valueList.each(function()
				{
					var $value = $(this);
					
					resultList.push(
					{
						value: shortenedValue(resultValue($value), 250),
						normal: $analyse.valueBy('statusCode/@code') != 'nullified' && checkValue($analyse, $reference, $value),
						bold: resultBold($value)
					});
				});
				
				//
				
				var $value2 = $analyse.findBy('value');
				
				if ($value2.length > 0)
				{
					resultList.push(
					{
						value: shortenedValue(resultValue($value2), 250),
						normal: $analyse.valueBy('statusCode/@code') != 'nullified' && checkValue($analyse, $reference, $value2),
						bold: resultBold($value2)
					});
					
					return resultList;
				}
				
				return resultList;
			}
			
			function resultBold($value)
			{
				return $value.valueBy('@codeSystem').startsWith('1.3.6.1.4.1.28284.6.2.1.267.') || $value.valueBy('translation/@codeSystem').startsWith('1.3.6.1.4.1.28284.6.2.1.267.');
			}
			
			function textValue()
			{
				return $analyse.valueBy('entryRelationship/observation/interpretationCode/originalText');
			}
			
			function remarkValue()
			{
				return $analyse.valueBy('entryRelationship/observation/text');
			}
			
			function referenceValue2()
			{
				var result = '';
				var $reference = $analyse.findBy('entryRelationship/observation/referenceRange/observationRange', 'referenceRange/observationRange', 'entryRelationship/observation/referenceRange/observationRange');
				
				result = referenceValue($reference.findBy('value'));
				result += (result != '' ? '\n' : '') + $reference.valueBy('text');
				
				return result;
			}
			
			return {
				code: $analyse.valueBy('code/@code'),
				name: $analyse.valueBy('code/@displayName'),
				resultList: result(),
				unit: $analyse.valueBy('entryRelationship/observation/value/@unit', 'value/@unit'),
				reference: referenceValue2(),
				text: shortenedValue(textValue(), 250),
				remark: remarkValue(),
				analyseList: findLevel3Analyses(),
				$analyse: $analyse
			}
		}
		
		function AnalyseLevel3($analyse)
		{
			this.$analyse = $analyse;
			
			function resultValue2()
			{
				var statusCode = $analyse.valueBy('statusCode/@code');
				var $value = $analyse.findBy('entryRelationship/observation/value');
				return Object.keys(STATUS_TEXT).includes(statusCode) ? STATUS_TEXT[statusCode] : resultValue($value);
			}
			
			function textValue()
			{
				return $analyse.valueBy('entryRelationship/observation/interpretationCode/originalText');
			}
			
			function remarkValue()
			{
				return $analyse.valueBy('entryRelationship/observation/text');
			}
			
			function referenceValue2()
			{
				var result = '';
				var $reference = $analyse.findBy('entryRelationship/observation/referenceRange/observationRange');
				
				result = referenceValue($reference.findBy('value'));
				result += (result != '' ? '\n' : '') + $reference.valueBy('text');
				
				return result;
			}
			
			return {
				code: $analyse.valueBy('code/@code'),
				name: $analyse.valueBy('code/@displayName'),
				result:
				{
					value: shortenedValue(resultValue2(), 250),
					normal: $analyse.valueBy('statusCode/@code') != 'nullified' && checkValue($analyse, $analyse.findBy('referenceRange/observationRange/value', 'entryRelationship/observation/referenceRange/observationRange/value'), $analyse.findBy('entryRelationship/observation/value'))
				},
				unit: $analyse.valueBy('entryRelationship/observation/value/@unit'),
				reference: referenceValue2(),
				text: shortenedValue(textValue(), 250),
				remark: remarkValue(),
				$analyse: $analyse
			}
		}
		
		function resultValue($value)
		{
			var result = '';
			
			if ($value.length == 0)
				return result;
			
			if ($value.hasAttr('value'))
				result = $value.attr('value');
			
			else if ($value.hasAttr('displayName'))
				result = $value.attr('displayName');
			
			else if ($value.hasAttr('code'))
				result = $value.attr('code');
			
			else if ($value.exists('high') || $value.exists('low'))
			{
				if ($value.exists('high'))
					result = 
						  ' <'
						+ ($value.exists('numerator/high[@inclusive="true"]') ? '=' : '')
						+ $value.valueBy('high/@value');
				
				if ($value.exists('low'))
					result += 
						  ' >'
						+ ($value.exists('numerator/low[@inclusive="true"]') ? '=' : '')
						+ $value.valueBy('low/@value');
			}
			
			else if ($value.exists('numerator/@value') && $value.exists('denominator/@value'))
				result = $value.valueBy('numerator/@value') + ':' + $value.valueBy('denominator/@value');
			
			else if ($value.exists('numerator/high') && $value.exists('denominator/high'))
				result = 
					  '<' 
					+ ($value.exists('numerator/high[@inclusive="true"]') ? '=' : '')
					+ $value.valueBy('numerator/high/@value')
					+ ':'
					+ $value.valueBy('denominator/high/@value');
			
			else if ($value.exists('numerator/low') && $value.exists('denominator/low'))
				result = 
					  '>' 
					+ ($value.exists('numerator/low[@inclusive="true"]') ? '=' : '')
					+ $value.valueBy('numerator/low/@value')
					+ ':'
					+ $value.valueBy('denominator/low/@value');
			
			else
				result = $value.text();
			
			return result;
		}
		
		function shortenedValue(value, length)
		{
		    var result = value;
		    
		    if (value.length > length)
		        result = value.substring(0, length) + '...';
		    
		    return result;
		}
		
		function referenceValue($reference)
		{
			var result = '';
			
			if ($reference.length == 0)
				return result;
			
			if ($reference.exists('low') && $reference.exists('high'))
				result = $reference.valueBy('low/@value') + ' - ' + $reference.valueBy('high/@value');
			
			else if (($reference.exists('low') && !$reference.exists('high')) || ($reference.exists('numerator/low') && !$reference.exists('numerator/high')))
			{
				result = 
					' >'
					+ ($reference.exists('low[@inclusive="true"]') || $reference.exists('numerator/high[@inclusive="true"]') || $reference.exists('numerator/low[@inclusive="true"]') ? '=' : '')
					+ ($reference.exists('low') ? $reference.valueBy('low/@value') : '')
					+ ($reference.exists('numerator/low') && $reference.exists('denominator/low') ? $reference.valueBy('numerator/low/@value') + ':' +  $reference.valueBy('denominator/low/@value') : '');
			}
			
			else if ((!$reference.exists('low') && $reference.exists('high')) || (!$reference.exists('numerator/low') && $reference.exists('numerator/high')))
			{
				result = 
					' <'
					+ ($reference.exists('high[@inclusive="true"]') || $reference.exists('numerator/high[@inclusive="true"]') || $reference.exists('numerator/low[@inclusive="true"]') ? '=' : '')
					+ ($reference.exists('high') ? $reference.valueBy('high/@value') : '')
					+ ($reference.exists('numerator/high') && $reference.exists('denominator/high') ? $reference.valueBy('numerator/high/@value') + ':' +  $reference.valueBy('denominator/high/@value') : '');
			}
			
			else if ($reference.exists('numerator') && $reference.exists('denominator'))
				result = $reference.valueBy('numerator/@value') + ':' + $reference.valueBy('denominator/@value');
			
			else if ($reference.exists('@displayName'))
				result = $reference.valueBy('@displayName');
				
			else if ($reference.exists('text'))
			    result = $reference.valueBy('text');
			
			else if ($reference.attr('xsi:type') == 'ED')
			    result = $reference.text();
			
			return result;
		}
		
		function checkValue($analyse, $referents, $value)
		{
			if ($referents.length == 0)
				return true;
			
			var result = false;
			var value = resultValue($value);
			
			if ($value.attr('xsi:type') == 'ED')
				return true;
			
			if ($referents.exists('low') && $referents.exists('high'))
			{
				result = 
					   (parseFloat($referents.valueBy('low/@value')) < parseFloat(value) && parseFloat(value) < parseFloat($referents.valueBy('high/@value')))
					|| ($referents.exists('low/@inclusive="true"') && $referents.valueBy('low/@value') == value)
					|| ($referents.exists('high/@inclusive="true"') && $referents.valueBy('high/@value') == value);
			}
			else if ($referents.exists('low') && !$referents.exists('high'))
			{
				var value = parseFloat(lowestValue($value));
				
				result = 
					   parseFloat($referents.valueBy('low/@value')) < parseFloat(value)
					|| ($referents.exists('low/@inclusive="true"') && $referents.valueBy('low/@value') == value);
			}
			else if (!$referents.exists('low') && $referents.exists('high'))
			{
				var value = parseFloat(highestValue($value));
				
				result = 
					   parseFloat($referents.valueBy('high/@value')) > parseFloat(value)
					|| ($referents.exists('high/@inclusive="true"') && $referents.valueBy('high/@value') == value);
			}
			else if ($referents.exists('numerator/high') && $referents.exists('denominator/high'))
			{
				if ($value.exists('denominator/low') && $value.exists('denominator/high'))
				{
					var value = $value.valueBy('denominator/low/@value') < $value.valueBy('denominator/high/@value') ? $value.valueBy('denominator/low/@value') : $value.valueBy('denominator/high/@value');
					result = parseFloat(value) < parseFloat($referents.valueBy('denominator/high/@value'));
				}
				else
				{
					result = 
						   parseFloat($value.valueBy('denominator/@value')) < parseFloat($referents.valueBy('denominator/high/@value'))
						|| ($referents.exists('numerator/high[@inclusive="true"]') && $value.valueBy('denominator/@value') == $referents.valueBy('denominator/high/@value'));
				}
			}
			else if ($referents.exists('numerator/low') && $referents.exists('denominator/low'))
			{
				if ($value.exists('denominator/low') && $value.exists('denominator/high'))
				{
					var value = parseFloat($value.valueBy('denominator/low/@value')) < parseFloat($value.valueBy('denominator/high/@value')) ? $value.valueBy('denominator/low/@value') : $value.valueBy('denominator/high/@value');
					result = parseFloat(value) > parseFloat($referents.valueBy('denominator/low/@value'));
				}
				else
				{
					result = 
						   parseFloat($value.valueBy('denominator/@value')) > parseFloat($referents.valueBy('denominator/low/@value'))
						|| ($referents.exists('numerator/low[@inclusive="true"]') && $value.valueBy('denominator/@value') == $referents.valueBy('denominator/low/@value'));
				}
			}
			else if ($referents.exists('numerator/@value') && $referents.exists('denominator/@value'))
			{
				if ($value.exists('denominator/low') && $value.exists('denominator/high'))
				{
					var value = parseFloat($value.valueBy('denominator/low/@value')) < parseFloat($value.valueBy('denominator/high/@value')) ? $value.valueBy('denominator/high/@value') : $value.valueBy('denominator/low/@value');
					result = parseFloat(value) < parseFloat($referents.valueBy('denominator/@value'));
				}
				else
				{
					result = parseFloat($value.valueBy('denominator/@value')) < parseFloat($referents.valueBy('denominator/@value'));
				}
			}
			else if ($referents.exists('@code') && $value.hasAttr('code'))
			{
				result = $referents.valueBy('@code') == $value.attr('code');
			}
			else if (!$referents.exists('low') && !$referents.exists('high') && $referents.text() != '')
			{
				result = value == $referents.text();
			}
			
			return result;
		}
		
		function lowestValue($value)
		{
			var data = [];
			
			if ($value.exists('@value'))
				data.push(parseFloat($value.valueBy('@value')));
			
			if ($value.exists('low/@value'))
				data.push(parseFloat($value.valueBy('low/@value')));
			
			if ($value.exists('high/@value'))
				data.push(parseFloat($value.valueBy('high/@value')));
			
			return data.sort()[0];
		}
		
		function highestValue($value)
		{
			var data = [];
			
			if ($value.exists('@value'))
				data.push(parseFloat($value.valueBy('@value')));
			
			if ($value.exists('low/@value'))
				data.push(parseFloat($value.valueBy('low/@value')));
			
			if ($value.exists('high/@value'))
				data.push(parseFloat($value.valueBy('high/@value')));
			
			return data.reverse()[0];
		}
		
		function analyzeInfo()
		{
			return {
				time: Convert.format(activeAnalyse.$analyse.valueBy('performer/time/@value', 'effectiveTime/@value'), 'yyyyMMddhhmm', 'dd.MM.yyyy hh:mm'),
				performer: activeAnalyse.$analyse.valueBy('performer/assignedEntity/representedOrganization/name'),
				substance: activeAnalyse.$analyse.valueBy('ext:specimen/ext:specimenNatural/ext:code/@displayName').toUpperCase(),
				adeque: activeAnalyse.$analyse.valueBy('ext:specimen/ext:subjectOf1/ext:specimenObservationEvent/ext:value/@displayName'),
				text: activeAnalyse.$analyse.valueBy('ext:specimen/ext:specimenNatural/ext:desc'),
				id: activeAnalyse.$analyse.valueBy('ext:specimen/ext:id/@extension'),
				takenTime: Convert.format(activeAnalyse.$analyse.valueBy('ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value'), 'yyyyMMddhhmm', 'dd.MM.yyyy hh:mm')
			}
		}
		
		return {
			init: function()
			{
				init();
			},
			show1: function(analyse)
			{
				return analyse.unit != '';
			},
			show2: function(analyse)
			{
				return analyse.unit == '' && analyse.reference != '';
			},
			show3: function(analyse)
			{
				return analyse.unit == '' && analyse.reference == '';
			},
			analyzeInfo: function()
			{
				return analyzeInfo();
			},
			analyseGroupList: analyseGroupList
		};
	}();
})(jQuery);
					]]></xsl:text>
				</script>
				<style type="text/css">
					<!-- Taavi 20.03.2015 : MANTIS 2971 - lisada rida .text-content {white-space:pre-line;} -->
					.text-content{
					    white-space: pre-line;
					}<!-- Üldine epikriisi stiil:ALGUS -->
					*{
					    box-sizing: border-box;
					    margin: 0;
					    padding: 0;
					}
					
					html{
					    width: 100%;
					}
					
					body{
					    background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					    color: #444e52;
					    font-family: helvetica, arial;
					    line-height: 1;
					}
					
					h1{
					    color: #0094bb;
					    font-size: 48px;
					    font-weight: bold;
					    text-transform: uppercase;
					}
					
					h2{
					    font-size: 24px;
					    font-weight: bold;
					    padding: 20px 0 10px 0;
					}
					
					.code{
					    color: #cdcdcd;
					    font-size: 34px;
					    font-weight: bold;
					    padding: 0;
					}
					
					.gray-color{
					    color: #cdcdcd;
					}
					
					.red-color{
					    color: #FF4B4B
					}
					
					
					h3{
					    font-size: 16px;
					    padding: 10px 0;
					}
					
					
					ul,
					li{
					    list-style: none;
					}
					
					table{
					    border-collapse: collapse;
					    border-spacing: 0;
					    margin: 0 0 10px 0;
					}
					
					th{
					    text-align: left;
					}
					
					td{
					    background-clip: padding-box;
					    text-align: left;
					}
					
					p{
					    padding: 10px 0;
					}
					
					hr{
					    clear: both;
					}
					
					a,
					a:visited{
					    color: #0094bb;
					    cursor: pointer;
					    -webkit-touch-callout: none;
					    -webkit-user-select: none;
					    -khtml-user-select: none;
					    -moz-user-select: none;
					    -ms-user-select: none;
					    user-select: none;
					}
					
					a:hover{
					    color: #994343;
					}
					
					#show-all-hidden-link{
					    clear: both;
					    margin-bottom: 20px;
					    text-decoration: underline;
					}
					
					.list-link{
					    text-decoration: underline;
					}
					
					/*ALGUS : Vaaria*/
					
					.right{
					    float: right;
					}
					
					.left{
					    float: left;
					}
					
					.blue-text{
					    color: #0094bb;
					}
					
					.bigger-text{
					    font-size: 16px;
					}
					
					.no-padding{
					    padding: 0;
					}
					
					.w-10{
					    width: 10%;
					}
					
					.w-12{
					    width: 12%;
					}
					
					.w-20{
					    width: 20%;
					}
					
					.w-40{
					    width: 40%;
					}
					
					.w-45{
					    width: 45%;
					}
					
					.w-50{
					    width: 50%;
					}
					
					.table-text-center{
					    text-align: center;
					    padding: 0;
					}
					
					.pointer-image{
					    cursor: pointer;
					}
					
					.nonselectable{
					    -webkit-touch-callout: none;
					    -webkit-user-select: none;
					    -khtml-user-select: none;
					    -moz-user-select: none;
					    -ms-user-select: none;
					    user-select: none;
					}
					/*lõpp : Vaaria*/
					#whole-Page-Wrapper{
					    width: 100%;
					}
					/*ALGUS : Menüü stiil*/
					#side-bar{
					    background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					    top: 0;
					    bottom: 0;
					    overflow: hidden;
					    position: fixed;
					    width: 110px;
					}
					
					#menu-list-container{
					    bottom: 85px;
					    overflow-y: auto;
					    position: absolute;
					    top: 0;
					    width: 127px;
					}
					
					#menu-list{
					    padding: 15px 0 0 0;
					    overflow: hidden;
					    text-align: center;
					    width: 110px;
					}
					
					#menu-list li{
					    margin: 10px 0;
					}
					
					.icon-container{
					    background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					    background-repeat: no-repeat;
					    background-position: center center;
					    height: 45px;
					    margin: 0 auto;
					    width: 45px;
					}
					
					#menu-list li a:hover .icon-container{
					    background-image: url('data:image/png;base64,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');
					
					}
					
					#menu-list li a{
					    text-decoration: none;
					}
					
					.menu-text{
					    clear: both;
					    color: #444e52;
					    display: block;
					    font-size: 12px;
					    font-weight: bold;
					    margin: 10px 0;
					    padding: 0;
					}
					
					.menu-image{
					    height: 45px;
					    width: 45px;
					}
					
					
					#side-bar-footer{
					    background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					    bottom: 0;
					    position: fixed;
					    text-align: center;
					    width: 110px;
					    padding: 10px 0 0 0;
					}
					
					/*LÕPP : menüü stiil*/
					
					/*ALUGS : terve leht*/
					#main-container{
					    left: 110px;
					    overflow-y: auto;
					    padding: 10px 0 50px 0;
					    position: absolute;
					    right: 0;
					}
					/*LÕPP : terve leht*/
					
					/*ALUGS : print*/
					
					#print-select{
					    background-color: #0094bb;
					    bottom: 10px;
					    display: none;
					    left: 120px;
					    position: fixed;
					    z-index: 6;
					    width: 300px;
					}
					
					
					.print-close-btn,
					.print-close-btn:visited{
					    color: #FFF;
					    float: right;
					    padding: 10px;
					    text-decoration: none;
					}
					
					.print-close-btn:hover{
					    color: #994343;
					}
					
					#print-table{
					    margin: 0 auto;
					    width: 290px;
					
					}
					
					#print-table tr th{
					    color: #FFF;
					    font-weight: normal;
					    padding: 10px;
					
					}
					
					#print-table tr td{
					    background-color: #f2f2f2;
					    border: 5px solid #0094bb;
					    color: #000;
					    font-size: 13px;
					    font-weight: normal;
					    padding: 10px;
					}
					/*LÕPP : print*/
					
					
					/*ALGUS: peitmine*/
					
					.show-in-print{
					    display: none;
					}
					
					.show-text-in-print{
					    display: none;
					}
					
					.show-cell-in-print{
					    display: none;
					}
					
					/*LÕPP: peitmine*/
					
					
					/*ALGUS : CHECKBOX STIIL*/
					label{
					    display: inline;
					}
					
					
					input[type = "checkbox"]{
					    margin-top: 10px;
					    display: none;
					    margin-top: 10px;
					}
					
					input[type = "checkbox"] + label{
					    background-color: #fafafa;
					    border: 1px solid #cacece;
					    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05), inset 0px 0px 10px 0px rgba(0, 0, 0, 0.05);
					    padding: 9px;
					    border-radius: 3px;
					    display: inline-block;
					    position: relative;
					}
					
					input[type = "checkbox"] + label:active,
					input[type = "checkbox"]:checked + label:active{
					    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05), inset 0px 1px 3px rgba(0, 0, 0, 0.1);
					}
					
					input[type = "checkbox"]:checked + label{
					    background-color: #e9ecee;
					    border: 1px solid #adb8c0;
					    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05), inset 0px 15px 10px 12px rgba(0, 0, 0, 0.05), inset 15px 10px 12px rgba(255, 255, 255, 0.1);
					    color: #99a1a7;
					}
					
					input[type = "checkbox"]:checked + label:after{
					    content: '\2714';
					    font-size: 14px;
					    position: absolute;
					    top: 0px;
					    left: 3px;
					    color: #0094bb;
					}
					/*LÕPP : CHECKBOX STIIL*/
					
					/*ALGUS : andbmeplokk*/
					
					.data-block{
					    padding: 10px 30px;
					    position: relative;
					    margin: 0 auto;
					    overflow: hidden;
					    width: 1085px;
					}
					
					/*LÕPP : andbmeplokk*/
					
					/*ALGUS: Versioon*/
					
					.hide-in-browser{
					    display: none;
					}
					
					#print-version-part{
					    display: none;
					}
					
					/*LÕPP: Versioon*/
					
					/*ALGUS : tabelid*/
					
					#top-small-table{
					    width: 250px;
					}
					
					#header-table{
					    clear: both;
					}
					
					.small-table{
					    font-size: 12px;
					    line-height: 17px;
					}
					
					.sub-header{
					    font-size: 16px;
					    font-weight: bold;
					}
					.sub-header-diagnoos{
						font-size: 12px;
						font-weight: bold;
					}
					
					.white-table{
					    background-color: #FFF;
					    width: 100%;
					}
					.visiidid-table{
						width: 100%;
						line-height: 27px;
						margin-top: 10px;
					}
					
					.table-with-list-link{
					    /*mozilla fix*/
					    border: 1px solid #d5d9dc;
					}
					
					.white-table tr td,
					.white-table tr th{
					
					    border: 1px solid #d5d9dc;
					    height: 44px;
					    padding: 0 10px;
					}
					
					.white-table tr.sub-header td{
					    border: none;
					    background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					    padding: 0;
					}
					.white-table tr.sub-header-diagnoos td{
					border: none;
					background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
					padding: 0;
					}
					
					.white-table tr th{
					    font-size: 12px;
					}
					
					tr.tr-open td{
					    background-color: #f2f2f2;
					    height: 0;
					}
					
					.openable{
					    display: none;
					    font-size: 12px;
					    line-height: 16px;
					    overflow: hidden;
					    padding: 10px;
					}
					
					.top-bottom-margin{
					    margin: 20px 0;
					}
					
					.top-margin{
					    margin-top: 20px;
					}
					
					.bottom-margin{
					    margin-bottom: 10px;
					}
					
					.no-bottom-margin{
					    margin-bottom: 0;
					}
					
					.no-top-padding{
					    padding-top: 0;
					}
					
					.no-bottom-padding{
					    padding-bottom: 0;
					}
					
					.show-cell-only-in-print{
					    display: none;
					}
					
					.shrinked-size{
					    clear: both;
					    float: none;
					    margin-bottom: 20px;
					}
					.shrinked-size h2{
					    font-size: 12px;
					    padding: 5px 0;
					}
					
					.shrinked-size h2.textMediumSize{
					    font-size: 16px;
					    padding: 5px 0;
					}
					.shrinked-size h2.textBiggerSize{
					    font-size: 24px;
					    padding: 5px 0;
					}
					
					.description-text{
					    font-size: 16px;
					}
					/*LÕPP : tabelid*/
					
					#tele-med-block{
					    display: table;
					
					}
					.ehk-table-container{
					    padding: 0 !important;
					}
					.radiology-ehk-table{
					    margin: 0;
					}
					.radiology-ehk-table tr td{
					    border-left: none;
					    border-right: none;
					}
					.radiology-ehk-table tr:first-child td{
					    border-top: none;
					}
					.radiology-ehk-table tr:last-child td{
					    border-bottom: none;
					}<!-- Üldine epikriisi stiil:LÕPP -->
					<!-- Surma tabeli stiil:ALGUS -->
					#table-death{
					    background-color: #0094bb;
					    border-radius: 20px;
					    color: #ffffff;
					    margin: 5px 0;
					    width: 100%;
					}
					#table-death td{
					    border: 4px solid #f2f2f2;
					    font-size: 16px;
					    height: 44px;
					    padding-left: 15px;
					    padding-right: 30px;
					    vertical-align: middle;
					}<!-- Surma tabeli stiil:LÕPP -->
					<!-- Analüüsi tabeli stiil:ALGUS -->

					#show-ref-link{
						text-decoration: underline;
					}

					#analysis-container {
						position:relative;
					}
					#analysis-table-container {
						width:698px;
						overflow:auto!important;                
						margin-left:327px;
					}
					
					#analysis-table thead tr:nth-child(2) th:nth-child(n + 5) {
						height: 55px!important;						
					}
					
					#analysis-table{	
						margin: 0;					
					}

					#analysis-table td,#analysis-table th:nth-child(n + 5) {
						text-align: center;					
					}

					#analysis-table td:nth-child(n + 5) {
						padding: 0;
					}
					#analysis-table td span{
						display: inline-block;
						padding: 15px 0;
					}				
					#analysis-table td hr:last-child{
						display: none;
					}					
					.analysis-cell-divider{
						border-top: 0px;
						border-left: 0px;
						border-right: 0px;
						border-bottom: 1px solid #d5d9dc;
						height: 1px;
					}
					
					#analysis-table td:nth-child(1) {
						position:absolute;
						width:43px;
						left:0;
						height:45px;
						padding-top:10px;
						background-color:#f7f7f7;
						
					}
					#analysis-table thead tr:nth-child(1) td {
						background-color:#f7f7f7;
					}


					#analysis-table th:nth-child(1) {
						position:absolute;
						display: table-cell;
						width:43px;
						left:0;
						height: 56px;
						top:auto;
						padding-top:10px;
						background-color:#f7f7f7;
						
					}

					#analysis-table td:nth-child(2) {
						background-color:#FFF;
						height:45px;
						left:42px;
						top:auto;
						padding-top:5px;
						position:absolute;
						width:174px;
						text-align: left;	
					}

					#analysis-table th:nth-child(2) {
						background-color:#FFF;
						height:56px;
						left:42px;
						top:auto;
						margin-top: 0;
						padding-top:10px;
						position:absolute;
						width:174px;
						text-align: left;	
					}

					#analysis-table td:nth-child(3) {
						background-color:#FFF;
						height:45px;
						left:215px;
						padding-top:5px;
						position:absolute;
						top:auto;
						width:114px;
						text-align: left;	

					}

					#analysis-table th:nth-child(3) {
						background-color:#FFF;
						height:56px;
						left:215px;
						padding-top:10px;
						position:absolute;
						top:auto;
						width:114px;
						text-align: left;	
					}

					#analysis-table td:nth-child(4) {
						background-color:#FFF;
						height:45px;
						display:none;
						left:328px;
						padding-top:5px;
						position:absolute;
						width:173px;
						text-align: left;	
					}

					#analysis-table th:nth-child(4) {
						background-color:#FFF;
						display:none;
						height:56px;
						left:328px;
						padding-top:10px;
						position:absolute;
						width:173px;
						text-align: left;	
					}
						
					<!-- Analüüsi tabeli stiil:LÕPP -->
					<!-- Objektiivse leiu tabeli stiil:ALGUS -->	

					.leid-list-link{
						text-decoration: underline;
					}
					.red-left-border{
						box-shadow:inset 8px 0px 0px -3px #bc1b21;
					}

					.table-cell-cover{
						background: -moz-linear-gradient(top, rgba(255,255,255,0) 0%, rgba(255,255,255,0) 30%, rgba(255,255,255,1) 85%, rgba(255,255,255,1) 99%); /* FF3.6+ */
						background: -webkit-gradient(linear, left top, left bottom, color-stop(0%,rgba(255,255,255,0)), color-stop(30%,rgba(255,255,255,0)), color-stop(85%,rgba(255,255,255,1)), color-stop(99%,rgba(255,255,255,1))); /* Chrome,Safari4+ */
						background: -webkit-linear-gradient(top, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* Chrome10+,Safari5.1+ */
						background: -o-linear-gradient(top, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* Opera 11.10+ */
						background: -ms-linear-gradient(top, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* IE10+ */
						background: linear-gradient(to bottom, rgba(255,255,255,0) 0%,rgba(255,255,255,0) 30%,rgba(255,255,255,1) 85%,rgba(255,255,255,1) 99%); /* W3C */
						filter: progid:DXImageTransform.Microsoft.gradient( startColorstr='#00ffffff', endColorstr='#ffffff',GradientType=0 ); /* IE6-9 */
						height: 32px;
						width: 100%;
						position: absolute;
						top: 0;
						left: 0;

					}

					.finding-openable{
						display:inline-block;
						position: relative;
						overflow:hidden;
					}

					.obj-finding{
						height: 31px;
						padding: 10px 0 0 0;
						margin: 0 0 10px 0;
					}					
					<!-- Objektiivse leiu tabeli stiil:LÕPP -->
					
					.inline-table {
						margin: 0!important;
						width: 100%;
						height: 100%;
					}
					
					.inline-table td {
						//border: 1px solid grey!important;
					}
					
					.inline-table tr:first-child td {
						border-top: 0!important;
					}
					
					.inline-table tr td:first-child {
						border-left: 0!important;
					}
					
					.inline-table tr:last-child td {
						border-bottom: 0!important;
					}
					
					.inline-table tr td:last-child {
						border-right: 0!important;
					}
					
					.analyse-date {
						width: 102px;
					}
					
					.analyse-specimen {
						width: 153px;
					}
					
					.analyse-name {
						width: 256px;
					}
					
					.analyse-result-1 {
						width: 102px;
					}
					
					.analyse-result-2 {
						width: 204px;
					}
					
					.analyse-result-3 {
						//width: 50%;
					}
					
					.analyse-unit {
						width: 102px;
						word-break: break-all;
					}
					
					.analyse-reference {
						//width: 30%;
					}
					
					.analyse-remark {
						font-style: italic;
						//width: 50%;
					}
					
					.analyse-not-normal {
						font-weight: bold;
						color: red;
					}
					
					.analyse-bold {
						font-weight: bold;
					}
				</style>
				<style type="text/css" media="print">
					<!-- Üldine prindi stiil:ALGUS -->
					@page {
					    size: auto;
					}
					*{
					    background-color: transparent;
					}
					body{
					    background-image: none;
					}
					
					thead{
					    display: table-header-group;
					    page-break-before: avoid !important;
					    page-break-inside: avoid !important;
					    page-break-after: avoid !important;
					}
					
					hr,
					h1,
					h2,
					td.subheader{
					    page-break-after: avoid !important;
					}
					
					.info-row:nth-child(2){
					    page-break-before: avoid !important;
					}
					
					.info-row{
					    page-break-after: avoid !important;
					}
					
					.tr-open{
					    page-break-before: avoid !important;
					}
					
					td,
					tr,
					th{
					    page-break-inside: avoid !important;
					    position: static;
					}
					th{
					    page-break-after: avoid !important;
					}
					
					hr{
					    width: 100%;
					    margin-top: 20px;
					    margin-bottom: 20px;
					    margin-left: auto;
					    margin-right: auto;
					}
					
					#main-container{
					    position: static;
					    display: block !important;
					    width: 1024px;
					}
					
					.data-block{
					    width: 1024px;
					    padding: 10px 0;
					
					}
					
					.print-together{
					    page-break-inside: avoid !important;
					}
					
					
					#side-bar,
					.hide-in-print{
					    display: none !important;
					}
					
					#print-select{
					    display: none !important;
					}
					
					.show-in-print{
					    display: block !important;
					}
					
					.show-version{
					    display: block !important;
					}
					
					.hide-block-in-print{
					    display: none !important;
					}
					.show-cell-in-print{
					    display: table-cell !important;
					}
					.show-text-in-print{
					    display: inline;
					}<!-- Üldine prindi stiil:LÕPP -->
					<!-- Analüüsi tabeli prindi stiil:ALGUS -->
					#analysis-table-container{
					    padding: 1px;
					    overflow: hidden;
					    margin-left: 0 !important;
					    width: 100% !important;
					}
					
					#analysis-table{
					    position: static;
					    width: 100% !important;
					}
					
					#analysis-table td:nth-child(1),
					#analysis-table th:nth-child(1){
					    display: none;
					    position: static;
					
					}
					
					#analysis-table td:nth-child(4),
					#analysis-table th:nth-child(4){
					    display: table-cell;
					    position: static;
					}
					
					#analysis-table td:nth-child(3),
					#analysis-table th:nth-child(3){
					    display: table-cell;
					    position: static;
					}
					
					#analysis-table td:nth-child(2),
					#analysis-table th:nth-child(2),
					#analysis-table td:nth-child(3),
					#analysis-table th:nth-child(3){
					    position: static;
					}
					
					#analysis-table thead tr td{
					    display: none !important;
					}
					
					.show-col-in-print{
					    display: table-cell !important;
					}
					
					.show-row-in-print{
					    display: table-row !important;
					}
					
					.hide-col-in-print{
					    display: none !important;
					}
					
					.hide-row-in-print{
					    display: none !important;
					}<!-- Analüüsi tabeli prindi stiil:LÕPP -->
					<!-- Objektiivse leiu tabeli prindi stiil:ALGUS -->
					.finding-openable{
					    height: auto;
					    position: static;
					    overflow: hidden;
					}<!-- Objektiivse leiu tabeli prindi stiil:LÕPP -->
				</style>
			</head>
			<body onload="Analyses.init()">
				<div id="whole-Page-Wrapper">
					<!-- sidebar and print menu -->
					<xsl:call-template name="Print"/>
					<!-- content -->
					<div id="main-container">
						<!-- main-container -->
						<xsl:call-template name="A"/>
						<xsl:call-template name="PrintPäis"/>
						<xsl:call-template name="Päis"/>
						<xsl:call-template name="Diagnoosid"/>
						<xsl:call-template name="LaboratoorsedUuringud"/>
						<xsl:call-template name="Uuringud"/>
						<xsl:call-template name="RadioloogilisedUuringud"/>
						<xsl:call-template name="PatoloogiaUuringud"/>
						<xsl:call-template name="KoloskoopiaUuringud"/>
						<xsl:call-template name="Operatsioonid"/>
						<xsl:call-template name="Ravimid"/>
						<xsl:call-template name="Immuniseerimine"/>
						<xsl:call-template name="HaiglasViibimised"/>
						<xsl:call-template name="Visiidid"/>
						<xsl:call-template name="Töövõimetuslehed"/>
						<xsl:call-template name="Arstid"/>
						<!-- /main-container -->
					</div>
					<!-- /whole-Page-Wrapper -->
				</div>
			</body>
		</html>
	</xsl:template>
	
	<xsl:strip-space elements="*" />
	
	<xsl:template match="@*|node()">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()"/>
		</xsl:copy>
	</xsl:template>
	
	<xsl:template name="A">
		<div id="xml" style="display:none">
			<xsl:text disable-output-escaping="yes">&lt;!--</xsl:text>
			<xsl:apply-templates/>
			<xsl:text disable-output-escaping="yes">--&gt;</xsl:text>
		</div>
	</xsl:template>
	
	<xsl:template match="*[name()='text']">
		<text><xsl:value-of select="translate(., '&#xA0;', '')"/></text>
	</xsl:template>
	
	<xsl:template match="comment()" priority="0"/>
	
	<!-- TEMPLATES -->
	<xsl:template name="Visiidid">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'AMBS']">
			<div id="Visiidid-block" class="data-block print-toggle">
				<a id="part-Visiidid" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Visiidid</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'AMBS']">
					<xsl:call-template name="VisiididVisiit">
						<xsl:with-param name="detailid" select="."/>
					</xsl:call-template>
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td/>
							<td class="hide-in-print table-text-right w-20">
								<a class="list-link toggle-link" block_name="visiidid{position()}" status_text="Kuva detailandmed;Peida detailandmed">Kuva detailandmed</a>
							</td>
						</tr>
					</table>
					<div id="div-visiidid-{position()}" class="tr-open show-in-print visiidid{position()}-openable">
						<xsl:call-template name="VisiididLõplikKliinilineDiagnoos">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedAnamnees">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedKokkuvõtePatsiendiRavist">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="ObjektiivneLeid">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
					</div>
					<xsl:if test="position() != last()">
						<hr/>
					</xsl:if>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<xsl:template name="HaiglasViibimised">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'HOSP']">
			<div id="HaiglasViibimised-block" class="data-block print-toggle">
				<a id="part-HaiglasViibimised" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Haiglas viibimised</h2>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'HOSP']">
					<xsl:call-template name="HaiglasViibimisedHaiglasViibimine">
						<xsl:with-param name="detailid" select="."/>
					</xsl:call-template>
					<table class="white-table no-bottom-margin">
						<tr class="sub-header blue-text">
							<td/>
							<td colspan="1" class="hide-in-print table-text-center w-20">
								<a class="list-link toggle-link" block_name="haiglasviibimised{position()}" status_text="Kuva detailandmed;Peida detailandmed">Kuva detailandmed</a>
							</td>
						</tr>
					</table>
					<div id="div-haiglasviibimised-{position()}" class="tr-open show-in-print haiglasviibimised{position()}-openable">
						<xsl:call-template name="HaiglasLõplikKliinilineDiagnoos">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedAnamnees">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedKokkuvõtePatsiendiRavist">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedSeisundVäljakirjutamisel">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
						<xsl:call-template name="HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks">
							<xsl:with-param name="component" select="urn:component"/>
						</xsl:call-template>
					</div>
					<xsl:if test="position() != last()">
						<hr/>
					</xsl:if>
				</xsl:for-each>
			</div>
		</xsl:if>
	</xsl:template>
	<xsl:template name="VisiididLõplikKliinilineDiagnoos">
		<xsl:param name="component"/>
		<xsl:for-each select="$component/urn:section[urn:code/@code = 'DGN']">
			<a id="part-diagnoos" class="bookmarklink"/>
			<h3 class="sub-header blue-text">Lõplik kliiniline diagnoos</h3>
			<table class="white-table no-bottom-margin">
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaigus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell table-text-center">
								<b>
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
								</b>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</table>
			<xsl:call-template name="patomorphologyTable">
				<xsl:with-param name="patomorphologyData" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN']"/>
			</xsl:call-template>
			<table class="white-table no-bottom-margin">
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN_COMPL']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaiguse tüsistused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN_COMPL']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell table-text-center">
								<b/>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'BY_ILLNESS']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Kaasuvad haigused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'BY_ILLNESS']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell table-text-center">
								<b>
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
								</b>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</table>
			<xsl:call-template name="patomorphologyTable">
				<xsl:with-param name="patomorphologyData" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'BY_ILLNESS']"/>
			</xsl:call-template>
			<table class="white-table no-bottom-margin">
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'OUTER']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Välispõhjus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'OUTER']/urn:value">
						<tr id="row_valispohjused">
							<td/>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell"/>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</table>
			<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']">
				<xsl:variable name="showKliinilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
				<xsl:variable name="showKliinilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
				<xsl:variable name="showPatoloogilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
				<xsl:variable name="showPatoloogilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
				<table class="white-table">
					<thead>
						<tr class="sub-header blue-text">
							<td colspan="6">Pahaloomulise kasvaja levik</td>
						</tr>
						<tr>
							<th>Paikmed</th>
							<xsl:if test="$showKliinilineTNM">
								<th>Kliinilne TNM</th>
							</xsl:if>
							<xsl:if test="$showKliinilineStaadium">
								<th>Kliinilne staadium</th>
							</xsl:if>
							<xsl:if test="$showPatoloogilineTNM">
								<th>Patoloogiline TNM</th>
							</xsl:if>
							<xsl:if test="$showPatoloogilineStaadium">
								<th>Patoloogiline staadium</th>
							</xsl:if>
							<th>Diferentseerumisaste</th>
						</tr>
					</thead>
					<tbody>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']">
							<tr>
								<td>
									<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.44.')]/@displayName"/>
								</td>
								<xsl:if test="$showKliinilineTNM">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
									</td>
								</xsl:if>
								<xsl:if test="$showKliinilineStaadium">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
									</td>
								</xsl:if>
								<xsl:if test="$showPatoloogilineTNM">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
									</td>
								</xsl:if>
								<xsl:if test="$showPatoloogilineStaadium">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
									</td>
								</xsl:if>
								<td class="table-text-center">
									<xsl:value-of select="urn:value[@codeSystem = '1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/>
								</td>
							</tr>
						</xsl:for-each>
					</tbody>
				</table>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="VisiididVisiit">
		<xsl:param name="detailid"/>
		<h2 class="no-bottom-margin">Algus:
			<span class="no-bottom-margin blue-text">
				<xsl:call-template name="Kuupäev">
					<xsl:with-param name="kuupäev" select="$detailid/urn:component/urn:section[urn:code/@code='AMBS']/urn:entry/urn:encounter/urn:effectiveTime/urn:low/@value"/>
				</xsl:call-template>
			</span>
			ja lõpp:
			<span class="no-bottom-margin blue-text">
				<xsl:call-template name="Kuupäev">
					<xsl:with-param name="kuupäev" select="$detailid/urn:component/urn:section[urn:code/@code='AMBS']/urn:entry/urn:encounter/urn:effectiveTime/urn:high/@value"/>
				</xsl:call-template>
			</span>
		</h2>
		<table class="visiidid-table">
			<tr>
				<td colspan="3">
					<b>Haigusjuhtum nr: </b>
					<xsl:value-of select="$detailid/urn:component/urn:section[urn:code/@code = 'AMBS']/urn:entry/urn:encounter/urn:id/@extension"/>
				</td>
			</tr>
			<tr>
				<td>
					<b>Viibis ravil: </b>
					<xsl:value-of select="$detailid/urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name"/>
				</td>
				<td>
					<b>Raviarst/koostaja: </b>
					<xsl:value-of select="$detailid/urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name/urn:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="$detailid/urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name/urn:family"/>
				</td>
				<td>
					<b>Eriala: </b>
					<xsl:value-of select="urn:author/urn:assignedAuthor/ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
				</td>
			</tr>
			<tr>
				<td colspan="3">
					<b>Saabumise viis: </b>
					<xsl:value-of select="$detailid/urn:component/urn:section[urn:code/@code = 'AMBS']/urn:entry/urn:encounter/ext:encounter/ext:admissionReferralSourceCode/@displayName"/>
				</td>
			</tr>
		</table>
		<xsl:for-each select="$detailid/urn:component/urn:section[urn:code/@code = 'AMBS']">
			<table class="white-table no-bottom-margin">
				<tr class="sub-header blue-text">
					<td colspan="10">Visiit</td>
				</tr>
				<tr>
					<th>Visiidi kuupäev</th>
					<th>Pöördumise erakorralisus</th>
					<th>Tüüp</th>
					<th>Liik</th>
				</tr>
				<xsl:for-each select="urn:entry/urn:encounter">
					<tr>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:entryRelationship/urn:encounter/urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>
							<xsl:value-of select="urn:entryRelationship/urn:encounter/urn:priorityCode/@displayName"/>
						</td>
						<td>
							<xsl:value-of select="urn:entryRelationship/urn:encounter/urn:code/urn:qualifier/urn:value[substring(@codeSystem, 1, 26) = '1.3.6.1.4.1.28284.6.2.1.32']/@displayName"/>
						</td>
						<td>
							<xsl:value-of select="urn:entryRelationship/urn:encounter/urn:code/urn:qualifier/urn:value[substring(@codeSystem, 1, 26) = '1.3.6.1.4.1.28284.6.2.1.30']/@displayName"/>
						</td>
					</tr>
				</xsl:for-each>
			</table>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="HaiglasViibimisedSeisundVäljakirjutamisel">
		<xsl:param name="component"/>
		<xsl:for-each select="$component/urn:section[urn:code/@code = 'STATE']">
			<h3 class="top-margin blue-text">
				<xsl:value-of select="urn:title"/>
			</h3>
			<xsl:for-each select="urn:entry/urn:observation[urn:code/@code = 'DEC']">
				<p class="text-content">
					<xsl:value-of select="urn:value/@code"/> - <xsl:value-of select="urn:value/@displayName"/>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:entry/urn:observation[urn:code/@code = 'BSTATE']">
				<p class="text-content">
					<xsl:value-of select="urn:value/@code"/>- 
					<xsl:value-of select="urn:value/@displayName"/>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:text/urn:paragraph/urn:content">
				<p class="text-content">
					<xsl:copy-of select="node()"/>
				</p>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks">
		<xsl:param name="component"/>
		<xsl:for-each select="$component/urn:section[urn:code/@code = 'REGIME']">
			<h3 class="top-margin blue-text">
				<xsl:value-of select="urn:title"/>
			</h3>
			<xsl:for-each select="urn:text/urn:paragraph/urn:content">
				<p class="text-content">
					<xsl:copy-of select="node()"/>
				</p>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="HaiglasViibimisedKokkuvõtePatsiendiRavist">
		<xsl:param name="component"/>
		<xsl:for-each select="$component/urn:section[urn:code/@code = 'SUM']">
			<h3 class="top-margin blue-text">
				<xsl:value-of select="urn:title"/>
			</h3>
			<xsl:for-each select="urn:text/urn:paragraph/urn:content">
				<p class="text-content">
					<xsl:copy-of select="node()"/>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:text/urn:list/urn:item">
				<p class="text-content">
					<xsl:copy-of select="urn:caption/node()"/>
					<br/>
					<xsl:copy-of select="urn:content/node()"/>
				</p>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="HaiglasViibimisedAnamnees">
		<xsl:param name="component"/>
		<xsl:for-each select="$component/urn:section[urn:code/@code = 'ANAM']">
			<h3 class="top-margin blue-text">
				<xsl:value-of select="urn:title"/>
			</h3>
			<xsl:for-each select="urn:text/urn:paragraph/urn:content">
				<p class="text-content">
					<xsl:copy-of select="node()"/>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:text/urn:list/urn:item">
				<p class="text-content">
					<xsl:copy-of select="urn:caption/node()"/>
					<br/>
					<xsl:copy-of select="urn:content/node()"/>
				</p>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="HaiglasLõplikKliinilineDiagnoos">
		<xsl:param name="component"/>
		<xsl:for-each select="$component/urn:section[urn:code/@code = 'DGN']">
			<a id="part-diagnoos" class="bookmarklink"/>
			<h3 class="top-margin blue-text">
				<xsl:value-of select="urn:title"/>
			</h3>
			<table class="white-table no-bottom-margin">
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaigus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell table-text-center">
								<b>
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
								</b>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</table>
			<xsl:call-template name="patomorphologyTable">
				<xsl:with-param name="patomorphologyData" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN']"/>
			</xsl:call-template>
			<table class="white-table no-bottom-margin">
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN_COMPL']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaiguse tüsistused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'MAIN_COMPL']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell table-text-center">
								<b/>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'BY_ILLNESS']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Kaasuvad haigused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'BY_ILLNESS']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell table-text-center">
								<b>
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
								</b>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</table>
			<xsl:call-template name="patomorphologyTable">
				<xsl:with-param name="patomorphologyData" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'BY_ILLNESS']"/>
			</xsl:call-template>
			<table class="white-table no-bottom-margin">
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'OUTER']">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Välispõhjus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'OUTER']/urn:value">
						<tr id="row_valispohjused">
							<td/>
							<td>
								<b>
									<xsl:value-of select="@code"/> - </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="diagnosis-table-last-cell"/>
						</tr>
					</xsl:for-each>
				</xsl:if>
			</table>
			<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']">
				<xsl:variable name="showKliinilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
				<xsl:variable name="showKliinilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
				<xsl:variable name="showPatoloogilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
				<xsl:variable name="showPatoloogilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
				<table class="white-table">
					<thead>
						<tr class="sub-header blue-text">
							<td colspan="6">Pahaloomulise kasvaja levik</td>
						</tr>
						<tr>
							<th>Paikmed</th>
							<xsl:if test="$showKliinilineTNM">
								<th>Kliinilne TNM</th>
							</xsl:if>
							<xsl:if test="$showKliinilineStaadium">
								<th>Kliinilne staadium</th>
							</xsl:if>
							<xsl:if test="$showPatoloogilineTNM">
								<th>Patoloogiline TNM</th>
							</xsl:if>
							<xsl:if test="$showPatoloogilineStaadium">
								<th>Patoloogiline staadium</th>
							</xsl:if>
							<th>Diferentseerumisaste</th>
						</tr>
					</thead>
					<tbody>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code = 'TNM']">
							<tr>
								<td>
									<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.44.')]/@displayName"/>
								</td>
								<xsl:if test="$showKliinilineTNM">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
									</td>
								</xsl:if>
								<xsl:if test="$showKliinilineStaadium">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
									</td>
								</xsl:if>
								<xsl:if test="$showPatoloogilineTNM">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
									</td>
								</xsl:if>
								<xsl:if test="$showPatoloogilineStaadium">
									<td>
										<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
									</td>
								</xsl:if>
								<td class="table-text-center">
									<xsl:value-of select="urn:value[@codeSystem = '1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/>
								</td>
							</tr>
						</xsl:for-each>
					</tbody>
				</table>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="HaiglasViibimisedHaiglasViibimine">
		<xsl:param name="detailid"/>
		<h2 class="no-bottom-margin">Algus:
				<span class="no-bottom-margin blue-text">
				<xsl:call-template name="Kuupäev">
					<xsl:with-param name="kuupäev" select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']/urn:entry/urn:encounter/urn:entryRelationship/urn:encounter[urn:code/@code = 'STAT']/urn:effectiveTime/urn:low/@value"/>
				</xsl:call-template>
			</span>
				ja lõpp:
				<span class="no-bottom-margin blue-text">
				<xsl:call-template name="Kuupäev">
					<xsl:with-param name="kuupäev" select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']/urn:entry/urn:encounter/urn:entryRelationship/urn:encounter[urn:code/@code = 'STAT']/urn:effectiveTime/urn:high/@value"/>
				</xsl:call-template>
			</span>
		</h2>
		<div>
			<b>Haigusjuhtum nr: </b>
			<xsl:value-of select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']/urn:entry/urn:encounter/urn:id/@extension"/>
		</div>
		<table class="visiidid-table">
			<tr>
				<td>
					<b>Viibis ravil: </b>
					<xsl:value-of select="$detailid/urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name"/>
				</td>
				<td>
					<b>Raviarst/koostaja: </b>
					<xsl:value-of select="$detailid/urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name/urn:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="$detailid/urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name/urn:family"/>
				</td>
				<td>
					<b>Eriala: </b>
					<xsl:value-of select="urn:author/urn:assignedAuthor/ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
				</td>
			</tr>
			<tr>
				<td>
					<b>Pöördumise erakorralisus: </b>
					<xsl:value-of select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']/urn:entry/urn:encounter/ext:encounter/ext:priorityCode/@displayName"/>
				</td>
				<td>
					<b>Saabumise viis: </b>
					<xsl:value-of select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']/urn:entry/urn:encounter/ext:encounter/ext:admissionReferralSourceCode/@displayName"/>
				</td>
				<td>
					<b>Haiglast lahkumise viis: </b>
					<xsl:value-of select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']/urn:entry/urn:encounter/ext:encounter/ext:dischargeDispositionCode/@displayName"/>
				</td>
			</tr>
		</table>
		<xsl:for-each select="$detailid/urn:component/urn:section[urn:code/@code = 'HOSP']">
			<table class="white-table no-bottom-margin">
				<tr class="sub-header blue-text">
					<td colspan="10">Osakonnas viibimine</td>
				</tr>
				<tr>
					<th>Kliinik</th>
					<th>Osakond</th>
					<th>Saabus</th>
					<th>Lahkus</th>
				</tr>
				<tr>
					<td>
						<xsl:value-of select="urn:entry/urn:encounter/urn:entryRelationship/urn:encounter[urn:code/@code = 'STAT']/urn:performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:name"/>
					</td>
					<td>
						<xsl:value-of select="urn:entry/urn:encounter/urn:entryRelationship/urn:encounter[urn:code/@code = 'STAT']/urn:performer/urn:assignedEntity/urn:representedOrganization/urn:name"/>
					</td>
					<td>
						<xsl:call-template name="KuupäevKellata">
							<xsl:with-param name="kuupäev" select="urn:entry/urn:encounter/urn:entryRelationship/urn:encounter[urn:code/@code = 'STAT']/urn:effectiveTime/urn:low/@value"/>
						</xsl:call-template>
					</td>
					<td>
						<xsl:call-template name="KuupäevKellata">
							<xsl:with-param name="kuupäev" select="urn:entry/urn:encounter/urn:entryRelationship/urn:encounter[urn:code/@code = 'STAT']/urn:effectiveTime/urn:high/@value"/>
						</xsl:call-template>
					</td>
				</tr>
			</table>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Ravimid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'DRUG']">
			<div id="Ravimid-block" class="data-block print-toggle">
				<a id="part-Ravimid" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Ravimid</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Retsepti/meditsiiniseadme väljakirjutamise kuupäev</th>
						<th>ATC kood ja nimetus/meditsiiniseadme rühm</th>
						<th>Ravimi väljastamise kuupäev apteegis</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:substanceAdministration">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:author/urn:time/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:choose>
									<xsl:when test="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@code and urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@displayName">
										<xsl:value-of select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@code"/>
										<xsl:text> </xsl:text>
										<xsl:value-of select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@displayName"/>
									</xsl:when>
									<xsl:otherwise>
										<xsl:value-of select="urn:administrationUnitCode/@displayName"/>
									</xsl:otherwise>
								</xsl:choose>
							</td>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Operatsioonid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'SUR']">
			<div id="Operatsioonid-block" class="data-block print-toggle">
				<a id="part-Operatsioonid" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Operatsioonid</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Kuupäev</th>
						<th>Nimetus</th>
						<th>Kirjeldus</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- TEMPLATES -->
	<xsl:template name="KoloskoopiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'KOLO']">
			<div id="KoloskoopiaUuringud-block" class="data-block print-toggle">
				<a id="part-KoloskoopiaUuringud" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Koloskoopia uuringud</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Kuupäev</th>
						<th>Uuringu kood ja nimetus</th>
						<th>Uuringu leid</th>
						<th>Uuringu leiu paige</th>
						<th>Uuringu leiu täpsustus</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="urn:code/@code"/> - 
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation/urn:value">
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation/urn:targetSiteCode">
									<xsl:value-of select="@displayName"/>,
									<xsl:value-of select="urn:originalText"/>
									<xsl:if test="position() != last()">
										<br/>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation">
									<xsl:value-of select="urn:text"/>
									<xsl:if test="position() != last()">
										<xsl:text>, </xsl:text>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="PatoloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PAT_PROC']">
			<div id="PatoloogiaUuringud-block" class="data-block print-toggle">
				<a id="part-PatoloogiaUuringud" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Patoloogia uuringud</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Uuringu kood ja nimetus LOINC järgi</th>
						<th>Proovimaterjali võtmise kuupäev</th>
						<th>Proovimaterjali tüüp</th>
						<th>Proovimaterjali adekvaatsus</th>
						<th>Uuringu paige</th>
						<th>Uuringu kirjeldus</th>
						<th>Uuringu tulemus</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr>
							<td>
								<xsl:value-of select="urn:code/@code"/>
								- <xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="ext:specimen/ext:specimenNatural/ext:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="ext:specimen/ext:subjectOf1/ext:specimenObservationEvent/ext:value/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="ext:specimen/ext:productOf/ext:process/ext:targetSiteCode/@displayName"/>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'PROC']/urn:text">
									<xsl:value-of select="node()"/>
									<xsl:if test="position() != last()">
										<xsl:text>, </xsl:text>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:value">
									<xsl:value-of select="@displayName"/>
									<xsl:if test="position() != last()">
										<xsl:text>, </xsl:text>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="RadioloogilisedUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'RG_PROC']">
			<div id="RadioloogilisedUuringud-block" class="data-block print-toggle">
				<a id="part-RadioloogilisedUuringud" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Radioloogilised uuringud</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Uuringu kood ja nimetus</th>
						<th>Kuupäev</th>
						<th>Uuringu paige/kehapiirkond</th>
						<th>Uuringu kirjeldus</th>
						<th>Uuringu tulemus</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr>
							<td>
								<xsl:value-of select="urn:code/@code"/>
								<xsl:if test="urn:code/@displayName"> - <xsl:value-of select="urn:code/@displayName"/>
								</xsl:if>
								<xsl:if test="urn:code/urn:translation/@displayName">, <xsl:value-of select="urn:code/urn:translation/@code"/> - <xsl:value-of select="urn:code/urn:translation/@displayName"/>
								</xsl:if>
								<xsl:for-each select="urn:code/urn:qualifier">
									<xsl:value-of select="@code"/>
									<xsl:if test="@displayName"> - <xsl:value-of select="@displayName"/>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:for-each select="urn:targetSiteCode">
									<xsl:value-of select="@displayName"/>
									<xsl:text> </xsl:text>
									<xsl:for-each select="urn:qualifier">
										<xsl:value-of select="urn:value/@displayName"/>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
									<xsl:if test="position() != last()">
										<br/>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'PROC']">
									<xsl:value-of select="urn:text"/>
									<xsl:if test="position() != last()">
										<xsl:text>, </xsl:text>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<xsl:value-of select="urn:value/@displayName"/>, 
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'PROC']">
									<xsl:value-of select="urn:value/@displayName"/>
									<xsl:if test="position() != last()">
										<xsl:text>, </xsl:text>
									</xsl:if>
								</xsl:for-each>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Uuringud">
		<a id="part-Uuringud" class="bookmarklink"/>
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PROC']">
			<div id="Uuringud-block" class="data-block print-toggle">
				<!--<a id="part-Uuringud" class="bookmarklink"/>-->
				<hr/>
				<h2 class="no-bottom-margin">Uuringud</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Kuupäev</th>
						<th>Nimetus</th>
						<th>Kirjeldus</th>
						<th>Tulemus</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="urn:code/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:text"/>
							</td>
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation/urn:value/@displayName"/>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Töövõimetuslehed">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'DOC']">
			<div id="Töövõimetuslehed-block" class="data-block print-toggle">
				<a id="part-Töövõimetuslehed" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Töövõimetuslehed</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>TVL alguskuupäev</th>
						<th>TVL lõpukuupäev</th>
						<th>Põhihaiguse diagnoos</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:act">
						<xsl:variable name="rowsCount" select="count(urn:entryRelationship/urn:act)"/>
						<xsl:for-each select="urn:entryRelationship/urn:act">
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/urn:low/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/urn:high/@value"/>
									</xsl:call-template>
								</td>
								<xsl:if test="position() = 1">
									<td rowspan="{$rowsCount}">
										<xsl:value-of select="../../urn:entryRelationship/urn:observation[urn:code/@code = 'DGN']/urn:value/@code"/>
										- 
										<xsl:value-of select="../../urn:entryRelationship/urn:observation[urn:code/@code = 'DGN']/urn:value/@displayName"/>
									</td>
									<td rowspan="{$rowsCount}">
										<a>
											<xsl:value-of select="../../urn:reference/urn:externalDocument/urn:code/@displayName"/>
											<xsl:text> nr </xsl:text>
											<xsl:value-of select="../../urn:reference/urn:externalDocument/urn:id/@extension"/>
										</a>
									</td>
								</xsl:if>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Arstid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PRF']">
			<div id="Arstid-block" class="data-block print-toggle">
				<a id="part-Arstid" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Arstid</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Nimi</th>
						<th>Eriala</th>
						<th>Arsti kood</th>
						<th>Tervishoiuasutuse nimi</th>
						<th>Kontaktandmed</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:encounter/urn:author/urn:assignedAuthor">
						<tr>
							<td>
								<xsl:value-of select="urn:assignedPerson/urn:name/urn:given"/>,
									<xsl:value-of select="urn:assignedPerson/urn:name/urn:family"/>
							</td>
							<td>
								<xsl:value-of select="ext:asLicencedEntity/ext:id/@extension"/>,
									<xsl:value-of select="ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
							</td>
							<td>
								<xsl:value-of select="urn:id/@extension"/>
							</td>
							<td>
								<xsl:value-of select="urn:representedOrganization/urn:name"/>
							</td>
							<td>
								<xsl:value-of select="urn:representedOrganization/urn:telecom/@value"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="LaboratoorsedUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
			<div id="LaboratoorsedUuringud-block" class="data-block print-toggle">
				<a id="part-LaboratoorsedUuringud" class="bookmarklink"/>
				<hr/>
				<h2>Laboratoorsed uuringud</h2>
				<br/>
				<div class="analyseList">
					<table class="white-table analyse-table">
						<thead>
							<tr>
								<th class="analyse-date">Kuupäev</th>
								<th class="analyse-specimen">Materjal</th>
								<th class="analyse-name">Analüüs</th>
								<th class="analyse-result-1">Tulemus</th>
								<th class="analyse-unit">Ühik</th>
								<th class="analyse-reference">Ref.väärtus</th>
							</tr>
						</thead>
						<tbody render-each="analyseGroup in Analyses.analyseGroupList">
							<tr>
								<td class="analyse-date" style="vertical-align:top;"><div style="margin-top:10px;"><a>{analyseGroup.specimen.time.text}</a></div></td>
								<td class="analyse-specimen" style="vertical-align:top;"><div style="margin-top:10px;">{analyseGroup.specimen.substance}</div></td>
								<td colspan="4" style="padding:0px;">
									<table class="white-table inline-table analyse-table">
										<tbody render-each="analyse1 in analyseGroup.analyseList">
											<tr render-if="Analyses.show1(analyse1)" class="analyse-row-1">
												<td class="analyse-name">{analyse1.name}</td>
												<td class="analyse-result-1" render-each="result in analyse1.resultList">
													<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal')">{result.value}</div>
												</td>
												<td class="analyse-unit">{analyse1.unit}</td>
												<td class="analyse-reference">{analyse1.reference}</td>
											</tr>
											<tr render-if="Analyses.show2(analyse1)" class="analyse-row-1">
												<td class="analyse-name">{analyse1.name}</td>
												<td colspan="2" class="analyse-result-2" render-each="result in analyse1.resultList">
													<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal')">{result.value}</div>
												</td>
												<td class="analyse-reference">{analyse1.reference}</td>
											</tr>
											<tr render-if="Analyses.show3(analyse1)" class="analyse-row-1">
												<td class="analyse-name">{analyse1.name}</td>
												<td colspan="3" class="analyse-result-3" render-each="result in analyse1.resultList">
													<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal')">{result.value}</div>
												</td>
											</tr>
											<tr render-if="analyse1.procedureText!= ''">
												<td class="analyse-name"/>
												<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse1.procedureText}</td>
											</tr>
											<tr render-if="analyse1.text != ''">
												<td class="analyse-name"></td>
												<td colspan="3" class="analyse-remark">Tulemuse tõlgendus: {analyse1.text}</td>
											</tr>
											<tr render-if="analyse1.remark != ''">
												<td class="analyse-name"></td>
												<td colspan="3" class="analyse-remark">Tulemuse märkus: {analyse1.remark}</td>
											</tr>
											<tr render-if="analyse1.analyseList.length > 0">
												<td colspan="4" style="padding:0px;">
													<table class="white-table inline-table analyse-table">
														<tbody render-each="analyse2 in analyse1.analyseList">
															<tr render-if="Analyses.show1(analyse2)" class="analyse-row-2">
																<td class="analyse-name"><div style="margin-left:25px;word-break:break-all;">{analyse2.name}</div></td>
																<td class="analyse-result-1" render-each="result in analyse2.resultList">
																	<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
																</td>
																<td class="analyse-unit">{analyse2.unit}</td>
																<td class="analyse-reference">{analyse2.reference}</td>
															</tr>
															<tr render-if="Analyses.show2(analyse2)" class="analyse-row-2">
																<td class="analyse-name"><div style="margin-left:25px;word-break:break-all;">{analyse2.name}</div></td>
																<td colspan="2" class="analyse-result-2" render-each="result in analyse2.resultList">
																	<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
																</td>
																<td class="analyse-reference">{analyse2.reference}</td>
															</tr>
															<tr render-if="Analyses.show3(analyse2)" class="analyse-row-2">
																<td class="analyse-name"><div style="margin-left:25px;word-break:break-all;">{analyse2.name}</div></td>
																<td colspan="3" class="analyse-result-3" render-each="result in analyse2.resultList">
																	<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
																</td>
															</tr>
															<tr render-if="analyse1.procedureText!= ''">
																<td class="analyse-name"/>
																<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse1.procedureText}</td>
															</tr>
															<tr render-if="analyse2.text != ''">
																<td class="analyse-name"></td>
																<td colspan="3" class="analyse-remark">Tulemuse tõlgendus: {analyse2.text}</td>
															</tr>
															<tr render-if="analyse2.remark != ''">
																<td class="analyse-name"></td>
																<td colspan="3" class="analyse-remark">Tulemuse märkus: {analyse2.remark}</td>
															</tr>
															<tr render-if="analyse2.analyseList.length > 0">
																<td colspan="4" style="padding:0px;">
																	<table class="white-table inline-table analyse-table">
																		<tbody render-each="analyse3 in analyse2.analyseList">
																			<tr render-if="Analyses.show1(analyse3)" class="analyse-row-3">
																				<td class="analyse-name"><div style="margin-left:50px;word-break:break-all;">{analyse3.name}</div></td>
																				<td render-attr="class: valuesIf(true, 'analyse-result-1', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																				<td class="analyse-unit">{analyse3.unit}</td>
																				<td class="analyse-reference">{analyse3.reference}</td>
																			</tr>
																			<tr render-if="Analyses.show2(analyse3)" class="analyse-row-3">
																				<td class="analyse-name"><div style="margin-left:50px;word-break:break-all;">{analyse3.name}</div></td>
																				<td colspan="2" render-attr="class: valuesIf(true, 'analyse-result-2', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																				<td class="analyse-reference">{analyse3.reference}</td>
																			</tr>
																			<tr render-if="Analyses.show3(analyse3)" class="analyse-row-3">
																				<td class="analyse-name"><div style="margin-left:50px;word-break:break-all;">{analyse3.name}</div></td>
																				<td colspan="3" render-attr="class: valuesIf(true, 'analyse-result-3', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																			</tr>
																			<tr render-if="analyse1.procedureText!= ''">
																				<td class="analyse-name"/>
																				<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse1.procedureText}</td>
																			</tr>
																			<tr render-if="analyse3.text != ''">
																				<td class="analyse-name"></td>
																				<td colspan="3" class="analyse-remark">Tulemuse tõlgendus: {analyse3.text}</td>
																			</tr>
																			<tr render-if="analyse3.remark != ''">
																				<td class="analyse-name"></td>
																				<td colspan="3" class="analyse-remark">Tulemuse märkus: {analyse3.remark}</td>
																			</tr>
																		</tbody>
																	</table>
																</td>
															</tr>
														</tbody>
													</table>
												</td>
											</tr>
										</tbody>
									</table>
								</td>
							</tr>
						</tbody>
					</table>
				</div>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Immuniseerimine">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'IMM']">
			<div id="Immuniseerimine-block" class="data-block print-toggle">
				<a id="part-Immuniseerimine" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Immuniseerimine</h2>
				<table class="white-table no-bottom-margin">
					<thead>
						<tr>
							<th>Immuniseerimise kuupäev</th>
							<th>Mille vastu immuniseeriti</th>
							<th>Immuun-preparaat</th>
							<th>Partii number</th>
							<th>Manustatud annus</th>
							<th>Manustamise kordsus</th>
							<th>Järgmine immuniseerimine alates</th>
						</tr>
					</thead>
					<tbody>
						<xsl:for-each select="urn:entry/urn:procedure">
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:for-each select="urn:methodCode">
										<xsl:value-of select="@displayName"/>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
								<td>
									<xsl:value-of select="urn:entryRelationship//urn:manufacturedMaterial/urn:name"/>
								</td>
								<td>
									<xsl:value-of
											select="urn:entryRelationship//urn:manufacturedMaterial/urn:lotNumberText"/>
								</td>
								<td>
									<xsl:value-of
											select="urn:entryRelationship/urn:substanceAdministration/urn:doseQuantity/@value"/>
									<xsl:text> </xsl:text>
									<xsl:value-of
											select="urn:entryRelationship/urn:substanceAdministration/urn:doseQuantity/@unit"/>
								</td>
								<td>
									<xsl:value-of select="urn:entryRelationship/urn:sequenceNumber/@value"/>
								</td>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev"
														select="urn:entryRelationship/urn:procedure[urn:code/@code='171279008']/urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</tr>
						</xsl:for-each>
					</tbody>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Diagnoosid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = '64572001']">
			<div id="Diagnoosid-block" class="data-block print-toggle">
				<a id="part-Diagnoosid" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Diagnoosid</h2>
				<table class="white-table no-bottom-margin">
					<tr>
						<th>Diagnoosi kood ja nimetus</th>
						<th>Diagnoosi liik</th>
						<th>Kuupäev</th>
						<th>Diagnoosi statistiline liik</th>
						<th>Arsti nimi ja eriala</th>
						<th>Viide (link tervikdokumendile)</th>
					</tr>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode]">
						<tr>
							<td>
								<b>
									<xsl:value-of select="urn:value/@code"/> - </b>
								<span>
									<xsl:value-of select="urn:value/@displayName"/>
								</span>
							</td>
							<td>
								<xsl:value-of select="urn:interpretationCode/@displayName"/>
							</td>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="urn:value/urn:qualifier/urn:value/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name/urn:given"/>
								<xsl:text> </xsl:text>
								<xsl:value-of select="urn:author/urn:assignedAuthor/urn:assignedPerson/urn:name/urn:family"/>
								<br/>
								<xsl:value-of select="urn:author/urn:assignedAuthor/ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
							</td>
							<td>
								<a>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/@displayName"/>
									<xsl:text> nr </xsl:text>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id/@extension"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="ObjektiivneLeid">
		<xsl:param name="component"/>
		<xsl:variable name="leiud" select="$component/urn:section[urn:code/@code = 'OBJFIND']"/>
		<!-- section Objektiivne leid -->
		<xsl:choose>
			<xsl:when test="$leiud/urn:entry/urn:observation[urn:code/@code = '64049009']">
				<table class="white-table no-bottom-margin">
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code = '64049009']">
						<thead>
							<xsl:if test="position() = 1">
								<tr class="sub-header blue-text">
									<td colspan="10">Objektiivne leid</td>
								</tr>
							</xsl:if>
						</thead>
						<tr>
							<th>Kuupäev</th>
							<th>Üldseisund</th>
							<th>Üldseisundi kirjeldus</th>
							<th class="hide-in-print table-text-center">
								<a class="leid-list-link toggle-link" block_name="leid{position()}" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
						<xsl:variable name="leiudYld" select="urn:entryRelationship/urn:observation[urn:code/@code = '363789004']"/>
						<xsl:variable name="leiudNahk" select="urn:entryRelationship/urn:observation[urn:code/@code = '364528001']"/>
						<xsl:variable name="leiudLimaskestad" select="urn:entryRelationship/urn:observation[urn:code/@code = '364550000']"/>
						<xsl:variable name="leiudLymf" select="urn:entryRelationship/urn:observation[urn:code/@code = '364108009']"/>
						<xsl:variable name="leiudKorvNinaNeel" select="urn:entryRelationship/urn:observation[urn:code/@code = '363989006']"/>
						<xsl:variable name="leiudKilpnaare" select="urn:entryRelationship/urn:observation[urn:code/@code = '364388004']"/>
						<xsl:variable name="leiudSilm" select="urn:entryRelationship/urn:observation[urn:code/@code = '363926002']"/>
						<xsl:variable name="leiudSydaJaVeresoon" select="urn:entryRelationship/urn:observation[urn:code/@code = '364066008']"/>
						<xsl:variable name="leiudHinga" select="urn:entryRelationship/urn:observation[urn:code/@code = '364048003']"/>
						<xsl:variable name="leiudSeede" select="urn:entryRelationship/urn:observation[urn:code/@code = '364142000']"/>
						<xsl:variable name="leiudNarvi" select="urn:entryRelationship/urn:observation[urn:code/@code = '363820009']"/>
						<xsl:variable name="leiudLuuLiigesLihas" select="urn:entryRelationship/urn:observation[urn:code/@code = '364561008']"/>
						<xsl:variable name="leiudRind" select="urn:entryRelationship/urn:observation[urn:code/@code = '364370007']"/>
						<xsl:variable name="leiudKuseJaSugu" select="urn:entryRelationship/urn:observation[urn:code/@code = '364178005']"/>
						<xsl:variable name="leiudPsyh" select="urn:entryRelationship/urn:observation[urn:code/@code = '363870007']"/>
						<xsl:variable name="readKokku" select="
								count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
								count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) +
								count($leiudRind) + count($leiudKuseJaSugu) + count($leiudPsyh)"/>
						<xsl:for-each select="$leiudYld">
							<tr>
								<xsl:if test="position() = 1">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="$leiudNahk">
							<tr>
								<xsl:if test="position() = 1 and count($leiudYld) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="$leiudLimaskestad">
							<tr>
								<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk)) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="$leiudLymf">
							<tr>
								<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad)) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="$leiudKorvNinaNeel">
							<tr>
								<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf)) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="$leiudKilpnaare">
							<tr>
								<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel)) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:call-template name="ObjektiivneLeidSilm">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudSilm"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
						<xsl:call-template name="ObjektiivneLeidSyda">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudSydaJaVeresoon"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
						<xsl:call-template name="ObjektiivneLeidHinga">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudHinga"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm) + count($leiudSydaJaVeresoon))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
						<xsl:call-template name="ObjektiivneLeidSeede">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudSeede"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
						<xsl:call-template name="ObjektiivneLeidNarvi">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudNarvi"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
						<xsl:call-template name="ObjektiivneLeidLuu">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudLuuLiigesLihas"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
						<xsl:for-each select="$leiudRind">
							<tr>
								<xsl:if test="
										position() = 1 and (count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
										count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas)) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="$leiudKuseJaSugu">
							<tr>
								<xsl:if test="
										position() = 1 and (count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) +
										count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) + count($leiudRind)) = 0">
									<td>
										<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
										</xsl:call-template>
									</td>
								</xsl:if>
								<td>
									<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
										<xsl:attribute name="class">red-left-border</xsl:attribute>
									</xsl:if>
									<xsl:value-of select="urn:code/@displayName"/>
								</td>
								<td>
									<xsl:value-of select="urn:text"/>
								</td>
								<td class="hide-in-print table-text-center"/>
							</tr>
						</xsl:for-each>
						<xsl:call-template name="ObjektiivneLeidPsyh">
							<xsl:with-param name="parentpos" select="position()"/>
							<xsl:with-param name="values" select="$leiudPsyh"/>
							<xsl:with-param name="parentcounts" select="(count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) + count($leiudRind) + count($leiudKuseJaSugu))"/>
							<xsl:with-param name="kuup" select="../../urn:effectiveTime/@value"/>
							<xsl:with-param name="readKokku" select="$readKokku"/>
						</xsl:call-template>
					</xsl:for-each>
				</table>
			</xsl:when>
			<xsl:when test="$leiud">
				<h3 class="top-margin blue-text">
					<xsl:value-of select="$leiud/urn:title"/>
				</h3>
				<xsl:for-each select="$leiud/urn:text/urn:paragraph/urn:content">
					<p class="text-content">
						<xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
			</xsl:when>
		</xsl:choose>
		<!-- section Antropomeetrilised näitajad -->
		<xsl:if test="count($leiud/urn:entry/urn:observation[urn:code/@code = '363809009']) + count($leiud/urn:entry/urn:observation[urn:code/@code = '50373000'])
				+ count($leiud/urn:entry/urn:observation[urn:code/@code = '60621009']) + count($leiud/urn:entry/urn:observation[urn:code/@code = '276361009']) + count($leiud/urn:entry/urn:observation[urn:code/@code = '420236003']) > 0">
			<table class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header blue-text">
						<td colspan="4"> Antropomeetrilised näitajad </td>
					</tr>
					<tr>
						<th>Kuupäev</th>
						<th>Antropomeetrilised näitajad</th>
						<th>Tulem</th>
						<th>Kirjeldus</th>
					</tr>
				</thead>
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code = '363809009']">
					<tr>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>Kehakaal</td>
						<td>
							<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
						</td>
						<td>
							<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
								<br/>
							</xsl:if>
							<xsl:value-of select="urn:text"/>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code = '50373000']">
					<tr>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>Pikkus</td>
						<td>
							<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
						</td>
						<td>
							<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
								<br/>
							</xsl:if>
							<xsl:value-of select="urn:text"/>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code = '60621009']">
					<tr>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>Kehamassi indeks</td>
						<td>
							<!-- calling KMI calculation template -->
							<xsl:call-template name="arvutaKMI">
								<xsl:with-param name="mass" select="urn:value/urn:numerator/@value"/>
								<xsl:with-param name="jagaja" select="urn:value/urn:denominator/@value"/>
							</xsl:call-template> &#160; <xsl:value-of select="urn:value/urn:numerator/@unit"/>/m<sup>2</sup>
						</td>
						<td>
							<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
								<br/>
							</xsl:if>
							<xsl:value-of select="urn:text"/>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code = '276361009']">
					<tr>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>Vööümbermõõt</td>
						<td>
							<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
						</td>
						<td>
							<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
								<br/>
							</xsl:if>
							<xsl:value-of select="urn:text"/>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code = '420236003']">
					<tr>
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>Kaelaümbermõõt</td>
						<td>
							<xsl:value-of select="urn:value/@value"/> &#160; <xsl:value-of select="urn:value/@unit"/>
						</td>
						<td>
							<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
								<br/>
							</xsl:if>
							<xsl:value-of select="urn:text"/>
						</td>
					</tr>
				</xsl:for-each>
			</table>
		</xsl:if>
		<!-- section Funktsioonide hindamine -->
		<xsl:variable name="funktshind" select="$leiud/urn:entry/urn:observation[urn:code/@code = '364644000']"/>
		<table class="white-table">
			<xsl:for-each select="$funktshind">
				<xsl:if test="position() = 1">
					<thead>
						<tr class="sub-header blue-text">
							<td colspan="4"> Funktsioonide hindamine </td>
						</tr>
						<tr>
							<th>Kuupäev</th>
							<th>Funktsioonide hindamine</th>
							<th>Hinnangu kirjeldus</th>
							<th>Abivahend(-id)</th>
						</tr>
					</thead>
				</xsl:if>
				<xsl:variable name="countFUNCVIS" select="count(urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCVIS'])"/>
				<xsl:variable name="countFUNCHEAR" select="count(urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCHEAR'])"/>
				<xsl:variable name="countFUNCSPEE" select="count(urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCSPEE'])"/>
				<xsl:variable name="countFUNCMOTO" select="count(urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCMOTO'])"/>
				<xsl:variable name="countFUNCMOV" select="count(urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCMOV'])"/>
				<xsl:variable name="countFUNCRESP" select="count(urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCRESP'])"/>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCVIS']">
					<tr>
						<td rowspan="{$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>Nägemine</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:supply">
								<xsl:if test="urn:code">
									<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
								<xsl:value-of select="urn:text"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCHEAR']">
					<tr>
						<xsl:if test="$countFUNCVIS = 0">
							<td rowspan="{$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
						</xsl:if>
						<td>Kuulmine</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:supply">
								<xsl:if test="urn:code">
									<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
								<xsl:value-of select="urn:text"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCSPEE']">
					<tr>
						<xsl:if test="$countFUNCVIS + $countFUNCHEAR = 0">
							<td rowspan="{$countFUNCSPEE+$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
						</xsl:if>
						<td>Kõne</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:supply">
								<xsl:if test="urn:code">
									<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
								<xsl:value-of select="urn:text"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCMOTO']">
					<tr>
						<xsl:if test="$countFUNCVIS + $countFUNCHEAR + $countFUNCSPEE = 0">
							<td rowspan="{$countFUNCMOTO+$countFUNCMOV+$countFUNCRESP}">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
						</xsl:if>
						<td>Motoorika</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:supply">
								<xsl:if test="urn:code">
									<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
								<xsl:value-of select="urn:text"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCMOV']">
					<tr>
						<xsl:if test="$countFUNCVIS + $countFUNCHEAR + $countFUNCSPEE + $countFUNCMOTO = 0">
							<td rowspan="{$countFUNCMOV+$countFUNCRESP}">
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
						</xsl:if>
						<td>Liikumine</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:supply">
								<xsl:if test="urn:code">
									<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
								<xsl:value-of select="urn:text"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'FUNCRESP']">
					<tr>
						<xsl:if test="$countFUNCVIS + $countFUNCHEAR + $countFUNCSPEE + $countFUNCMOTO + $countFUNCMOV = 0">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
						</xsl:if>
						<td>Hingamine</td>
						<td>
							<xsl:value-of select="urn:text"/>
						</td>
						<td>
							<xsl:for-each select="urn:entryRelationship/urn:supply">
								<xsl:if test="urn:code">
									<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>: </xsl:if>
								<xsl:value-of select="urn:text"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
			</xsl:for-each>
		</table>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidSilm:START -->
	<xsl:template name="ObjektiivneLeidSilm">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}silm{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<xsl:for-each select="urn:entryRelationship">
							<xsl:value-of select="urn:observation/urn:code/@displayName"/>:
								<xsl:value-of select="urn:observation/urn:value/@value"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}silm{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}silm{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}silm{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidSyda:START -->
	<xsl:template name="ObjektiivneLeidSyda">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}syda{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<!-- vererõhk -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = '392570002']">
							<xsl:value-of select="urn:code/@displayName"/>
							<br/>
							<xsl:for-each select="urn:entryRelationship/urn:observation">
								<xsl:value-of select="urn:code/@displayName"/>, <xsl:value-of select="urn:targetSiteCode/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
								<xsl:value-of select="urn:value/@unit"/>
								<br/>
							</xsl:for-each>
						</xsl:for-each>
						<!-- pulss -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = '364075005']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
							<xsl:value-of select="urn:value/@unit"/>
							<br/>
						</xsl:for-each>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}syda{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}syda{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}syda{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidHinga:START -->
	<!-- TAA 25.05.2016 -->
	<xsl:template name="ObjektiivneLeidHinga">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}hinga{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<!-- norskamine -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'SNOR']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!-- sage väsimus -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'TIRED']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!--hingamisseisakud-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'BRHALTS']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!--visuaalne mandibulaarne retrognaatia-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'VMR']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}hinga{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}hinga{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}hinga{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- negationIndMap : TAA 25.05.2016 -->
	<xsl:template name="negationIndMap">
		<xsl:choose>
			<xsl:when test="@negationInd = 'true'">
				<xsl:text>Ei</xsl:text>
			</xsl:when>
			<xsl:when test="@negationInd = 'false'">
				<xsl:text>Jah</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:text>Määramata</xsl:text>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidSeede:START -->
	<xsl:template name="ObjektiivneLeidSeede">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}seede{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<!-- suu limaskest/suuõõs -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'ORCAV_MUC']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<!-- hambad -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'TEETH']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<!--kõhu palpatsiooni leid-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code = 'ABDPALP']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}seede{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}seede{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}seede{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidNarvi:START -->
	<xsl:template name="ObjektiivneLeidNarvi">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}narv{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}narv{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}narv{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}narv{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidLuu:START -->
	<xsl:template name="ObjektiivneLeidLuu">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td>
					<xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}luu{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}luu{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}luu{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}luu{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- sub:template ObjektiivneLeidPsyh:START -->
	<xsl:template name="ObjektiivneLeidPsyh">
		<xsl:param name="parentpos"/>
		<xsl:param name="values"/>
		<xsl:param name="parentcounts"/>
		<xsl:param name="kuup"/>
		<xsl:param name="readKokku"/>
		<xsl:for-each select="$values">
			<tr>
				<xsl:if test="position() = 1 and $parentcounts = 0">
					<td>
						<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="$kuup"/>
						</xsl:call-template>
					</td>
				</xsl:if>
				<td><xsl:if test="urn:interpretationCode/@code = 'FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}psyh{position()}" class="finding-openable finding-openable-leid{$parentpos} obj-finding ">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}psyh{position()}" class="table-cell-cover table-cell-cover-leid{$parentpos}"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}psyh{position()}" type="checkbox" class="leid-checkbox leid-checkbox-leid{$parentpos} opening-checkbox"/>
					<label for="check-leid-{$parentpos}psyh{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="patomorphologyTable">
		<xsl:param name="patomorphologyData"/>
		<xsl:for-each select="$patomorphologyData">
			<xsl:variable name="totalMainDiferentseerumiseAste" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')])"/>
			<xsl:variable name="totalMainPahaloomuliseKasvajaLevik" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[urn:qualifier])"/>
			<xsl:variable name="totalMainResiduaaltuumor" select="count(urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon1" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:entryRelationship/urn:observation[@negationInd = 'true'])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon2" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:entryRelationship/urn:observation)"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon" select="$totalMainLümfovaskulaarneInvasioon2 - $totalMainLümfovaskulaarneInvasioon1"/>
			<xsl:variable name="totalMainStaadium" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')])"/>
			<xsl:variable name="totalCells" select="$totalMainDiferentseerumiseAste + $totalMainPahaloomuliseKasvajaLevik + $totalMainResiduaaltuumor + $totalMainLümfovaskulaarneInvasioon + $totalMainStaadium"/>
			<xsl:if test="$totalCells != 0">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header-diagnoos">
						<td colspan="5">Kasvaja andmed</td>
					</tr>
					<tr>
						<xsl:if test="$totalMainDiferentseerumiseAste != 0">
							<th>Diferentseerumise aste</th>
						</xsl:if>
						<xsl:if test="$totalMainPahaloomuliseKasvajaLevik != 0">
							<th>Pahaloomulise kasvaja levik</th>
						</xsl:if>
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<th>Residuaaltuumor</th>
						</xsl:if>
						<xsl:if test="$totalMainLümfovaskulaarneInvasioon != 0">
							<th>Lümfovaskulaarne invasioon</th>
						</xsl:if>
						<xsl:if test="$totalMainStaadium != 0">
							<th class="diagnosis-table-last-cell">Staadium </th>
						</xsl:if>
					</tr>
					<tr>
						<xsl:if test="$totalMainDiferentseerumiseAste != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')]/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainPahaloomuliseKasvajaLevik != 0">
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[urn:qualifier/urn:value]">
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
									<xsl:value-of select="@displayName"/>
									<xsl:text> </xsl:text>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/urn:value/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainLümfovaskulaarneInvasioon != 0">
							<xsl:choose>
								<xsl:when test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/@negationInd = 'false'">
									<td> esineb lümfovaskulaarne invasioon </td>
								</xsl:when>
								<xsl:when test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:entryRelationship/urn:observation[not(@negationInd)]">
									<td> esineb lümfovaskulaarne invasioon </td>
								</xsl:when>
								<xsl:otherwise>
									<td> </td>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:if>
						<xsl:if test="$totalMainStaadium != 0">
							<td class="diagnosis-table-last-cell table-text-center">
								<xsl:value-of select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')]/@displayName"/>
							</td>
						</xsl:if>
					</tr>
				</table>
			</xsl:if>
			<xsl:if test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'PAT']">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header-diagnoos">
						<td>Patomorfoloogiline diagnoos</td>
					</tr>
					<xsl:for-each select="$patomorphologyData/urn:entryRelationship[urn:observation/urn:interpretationCode/@code = 'PAT']">
						<tr>
							<td>
								<xsl:value-of select="urn:observation/urn:value/@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<!--gerli-->
	<xsl:template name="LaboriVäärtus">
		<xsl:param name="andmed"/>
		<xsl:param name="kuva"/>
		<xsl:choose>
			<xsl:when test="$andmed/@value">
				<xsl:value-of select="$andmed/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/@displayName and $kuva = 'true'">
				<xsl:value-of select="$andmed/@displayName"/>
			</xsl:when>
			<xsl:when test="$andmed/@code">
				<xsl:value-of select="$andmed/@code"/>
			</xsl:when>
			<!-- lisa algus-->
			<xsl:when test="$andmed/urn:high/@value or $andmed/urn:low/@value">
				<xsl:if test="$andmed/urn:high/@value">
					<xsl:text> &lt;</xsl:text>
					<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive = 'true'">
						<xsl:text>=</xsl:text>
					</xsl:if>
					<xsl:value-of select="$andmed/urn:high/@value"/>
				</xsl:if>
				<xsl:if test="$andmed/urn:low/@value">
					<xsl:text> &gt;</xsl:text>
					<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive = 'true'">
						<xsl:text>=</xsl:text>
					</xsl:if>
					<xsl:value-of select="$andmed/urn:low/@value"/>
				</xsl:if>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/@value and $andmed/urn:denominator/@value">
				<xsl:value-of select="$andmed/urn:numerator/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/urn:high/@value and $andmed/urn:denominator/urn:high/@value">
				<xsl:text>&lt;</xsl:text>
				<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive = 'true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:value-of select="$andmed/urn:numerator/urn:high/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/urn:high/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/urn:low/@value and $andmed/urn:denominator/urn:low/@value">
				<xsl:text>&gt;</xsl:text>
				<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive = 'true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:value-of select="$andmed/urn:numerator/urn:low/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/urn:low/@value"/>
			</xsl:when>
			<!-- lisa lõpp-->
			<xsl:otherwise>
				<xsl:value-of select="$andmed"/>
			</xsl:otherwise>
		</xsl:choose>
		<!--gerli-->
	</xsl:template>
	<xsl:template name="Referents">
		<xsl:param name="ref"/>
		<xsl:value-of select="$ref"/>
		<xsl:choose>
			<xsl:when test="$ref/urn:low/@value and $ref/urn:high/@value">
				<xsl:value-of select="$ref/urn:low/@value"/>
				<xsl:text> - </xsl:text>
				<xsl:value-of select="$ref/urn:high/@value"/>
			</xsl:when>
			<xsl:when test="$ref/urn:low/@value and not($ref/urn:high/@value) or $ref/urn:numerator/urn:low/@value and not($ref/urn:numerator/urn:high/@value)">
				<xsl:text> &gt;</xsl:text>
				<xsl:if test="$ref/urn:low/@inclusive = 'true' or $ref/urn:numerator/urn:high/@inclusive = 'true' or $ref/urn:numerator/urn:low/@inclusive = 'true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:if test="$ref/urn:low/@value">
					<xsl:value-of select="$ref/urn:low/@value"/>
				</xsl:if>
				<xsl:if test="$ref/urn:numerator/urn:low/@value and $ref/urn:denominator/urn:low/@value">
					<xsl:value-of select="$ref/urn:numerator/urn:low/@value"/>
					<xsl:text>:</xsl:text>
					<xsl:value-of select="$ref/urn:denominator/urn:low/@value"/>
				</xsl:if>
			</xsl:when>
			<xsl:when test="not($ref/urn:low/@value) and $ref/urn:high/@value or not($ref/urn:numerator/urn:low/@value) and $ref/urn:numerator/urn:high/@value">
				<xsl:text> &lt;</xsl:text>
				<xsl:if test="$ref/urn:high/@inclusive = 'true' or $ref/urn:numerator/urn:high/@inclusive = 'true' or $ref/urn:numerator/urn:low/@inclusive = 'true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:if test="$ref/urn:high/@value">
					<xsl:value-of select="$ref/urn:high/@value"/>
				</xsl:if>
				<xsl:if test="$ref/urn:numerator/urn:high/@value and $ref/urn:denominator/urn:high/@value">
					<xsl:value-of select="$ref/urn:numerator/urn:high/@value"/>
					<xsl:text>:</xsl:text>
					<xsl:value-of select="$ref/urn:denominator/urn:high/@value"/>
				</xsl:if>
			</xsl:when>
			<!-- Lisa algus -->
			<xsl:when test="$ref/urn:numerator/@value and $ref/urn:denominator/@value">
				<xsl:value-of select="$ref/urn:numerator/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$ref/urn:denominator/@value"/>
			</xsl:when>
			<!-- Lisa lõpp -->
			<xsl:when test="$ref/@displayName">
				<xsl:value-of select="$ref/@displayName"/>
			</xsl:when>
		</xsl:choose>
		<xsl:text> </xsl:text>
		<!--<xsl:value-of select="$ref/@unit"/>-->
	</xsl:template>
	<!-- helper templates -->
	<!-- tpl:START -->
	<xsl:template name="Nimi">
		<xsl:param name="nimi"/>
		<xsl:for-each select="$nimi">
			<xsl:choose>
				<xsl:when test="urn:given">
					<xsl:value-of select="urn:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="urn:family"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="KuupäevKellata">
		<xsl:param name="kuupäev"/>
		<xsl:if test="substring($kuupäev, 7, 2) != ''">
			<xsl:value-of select="substring($kuupäev, 7, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 5, 2) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 5, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 1, 4) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 1, 4)"/>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Kuupäev">
		<xsl:param name="kuupäev"/>
		<xsl:if test="substring($kuupäev, 7, 2) != ''">
			<xsl:value-of select="substring($kuupäev, 7, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 5, 2) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 5, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 1, 4) != ''">
			<xsl:text>.</xsl:text>
			<xsl:value-of select="substring($kuupäev, 1, 4)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 9, 2) != ''">
			<xsl:text> </xsl:text>
			<xsl:value-of select="substring($kuupäev, 9, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 11, 2) != ''">
			<xsl:text>:</xsl:text>
			<xsl:value-of select="substring($kuupäev, 11, 2)"/>
		</xsl:if>
		<xsl:if test="substring($kuupäev, 13, 2) != ''">
			<xsl:text>:</xsl:text>
			<xsl:value-of select="substring($kuupäev, 13, 2)"/>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="arvutaKMI">
		<xsl:param name="mass"/>
		<xsl:param name="jagaja"/>
		<xsl:value-of select="format-number(($mass div $jagaja), '#.00')"/>
	</xsl:template>
	<!-- /helper templates -->
	<!-- tpl:Print -->
	<xsl:template name="Print">
		<div id="side-bar" class="hide-in-print">
			<div id="menu-list-container">
				<ul id="menu-list">
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = '64572001']">
						<li>
							<a href="#part-Diagnoosid">
								<div class="icon-container"/>
								<span class="menu-text">Diagnoosid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']">
						<li>
							<a href="#part-LaboratoorsedUuringud">
								<div class="icon-container"/>
								<span class="menu-text">Laboratoorsed uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="
						urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PROC']
						or urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'RG_PROC']
						or urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PAT_PROC']
						or urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code = 'KOLO']
						">
						<li>
							<a href="#part-Uuringud">
								<div class="icon-container"/>
								<span class="menu-text">Uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'SUR']">
						<li>
							<a href="#part-Operatsioonid">
								<div class="icon-container"/>
								<span class="menu-text">Operatsioonid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'DRUG']">
						<li>
							<a href="#part-Ravimid">
								<div class="icon-container"/>
								<span class="menu-text">Ravimid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'IMM']">
						<li>
							<a href="#part-Immuniseerimine">
								<div class="icon-container"/>
								<span class="menu-text">Immuniseerimine</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'HOSP']">
						<li>
							<a href="#part-HaiglasViibimised">
								<div class="icon-container"/>
								<span class="menu-text">Haiglas viibimised</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'AMBS']">
						<li>
							<a href="#part-Visiidid">
								<div class="icon-container"/>
								<span class="menu-text">Visiidid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'DOC']">
						<li>
							<a href="#part-Töövõimetuslehed">
								<div class="icon-container"/>
								<span class="menu-text">Töövõimetuslehed</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PRF']">
						<li>
							<a href="#part-Arstid">
								<div class="icon-container"/>
								<span class="menu-text">Arstid</span>
							</a>
						</li>
					</xsl:if>
				</ul>
			</div>
			<div id="side-bar-footer">
				<img class="menu-image pointer-image" onclick="showPrintOptions()" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi"/>
				<p class="menu-text">Print</p>
			</div>
		</div>
		<div id="print-select">
			<a href="javascript:showPrintOptions()" class="print-close-btn">X</a>
			<table id="print-table">
				<tr>
					<th>Milliseid andmeid soovid printida:</th>
				</tr>
				<tr>
					<td>
						<input type="checkbox" class="print-checkbox" id="print-all" onChange="checkOptions('all')" value="All" checked="checked"/>
						<label for="print-all" class="nonselectable"/>
						Kõik</td>
				</tr>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = '64572001']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Diagnoosid" onChange="checkOptions('Diagnoosid')" checked="checked" value="Diagnoosid"/>
							<label for="print-Diagnoosid" class="nonselectable"/>
							Diagnoosid </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'ANA']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-LaboratoorsedUuringud" onChange="checkOptions('LaboratoorsedUuringud')" checked="checked" value="LaboratoorsedUuringud"/>
							<label for="print-LaboratoorsedUuringud" class="nonselectable"/>
							Laboratoorsed uuringud </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Uuringud" onChange="checkOptions('Uuringud')" checked="checked" value="Uuringud"/>
							<label for="print-Uuringud" class="nonselectable"/>
							Uuringud </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'RG_PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-RadioloogilisedUuringud" onChange="checkOptions('RadioloogilisedUuringud')" checked="checked" value="RadioloogilisedUuringud"/>
							<label for="print-RadioloogilisedUuringud" class="nonselectable"/>
							Radioloogilised uuringud </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PAT_PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-PatoloogiaUuringud" onChange="checkOptions('PatoloogiaUuringud')" checked="checked" value="PatoloogiaUuringud"/>
							<label for="print-PatoloogiaUuringud" class="nonselectable"/>
							Patoloogia uuringud </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'KOLO']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-KoloskoopiaUuringud" onChange="checkOptions('KoloskoopiaUuringud')" checked="checked" value="KoloskoopiaUuringud"/>
							<label for="print-KoloskoopiaUuringud" class="nonselectable"/>
							Koloskoopia uuringud </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'SUR']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Operatsioonid" onChange="checkOptions('Operatsioonid')" checked="checked" value="Operatsioonid"/>
							<label for="print-Operatsioonid" class="nonselectable"/>
							Operatsioonid </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'DRUG']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Ravimid" onChange="checkOptions('Ravimid')" checked="checked" value="Ravimid"/>
							<label for="print-Ravimid" class="nonselectable"/>
							Ravimid </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'IMM']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Immuniseerimine" onChange="checkOptions('Immuniseerimine')" checked="checked" value="Immuniseerimine"/>
							<label for="print-Immuniseerimine" class="nonselectable"/>
							Immuniseerimine </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'HOSP']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-HaiglasViibimised" onChange="checkOptions('HaiglasViibimised')" checked="checked" value="HaiglasViibimised"/>
							<label for="print-HaiglasViibimised" class="nonselectable"/>
							Haiglas viibimised </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'AMBS']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Visiidid" onChange="checkOptions('Visiidid')" checked="checked" value="Visiidid"/>
							<label for="print-Visiidid" class="nonselectable"/>
							Visiidid </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'DOC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Töövõimetuslehed" onChange="checkOptions('Töövõimetuslehed')" checked="checked" value="Töövõimetuslehed"/>
							<label for="print-Töövõimetuslehed" class="nonselectable"/>
							Töövõimetuslehed </td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code = 'PRF']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-Arstid" onChange="checkOptions('Arstid')" checked="checked" value="Arstid"/>
							<label for="print-Arstid" class="nonselectable"/>
							Arstid </td>
					</tr>
				</xsl:if>
				<tr>
					<td class="table-text-center">
						<img class="pointer-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi" onclick="printpage()"/>
					</td>
				</tr>
			</table>
		</div>
	</xsl:template>
	<!-- /tpl:Print -->
	<!-- /tpl:PrintPäis -->
	<!--gerli muutis-->
	<xsl:template name="PrintPäis">
		<div id="print-version-part" class="data-block show-only-in-print">
			<p>
				<xsl:for-each select="urn:setId">
					<b>Haigusjuhtumi nr <xsl:value-of select="@extension"/>. </b>
				</xsl:for-each> Väljavõte: <xsl:value-of select="urn:code/@displayName"/> nr
					<xsl:value-of select="urn:id/@extension"/>
			</p>
			<hr/>
		</div>
		<div id="print-version-all" class="data-block show-version hide-in-browser">
			<p>
				<xsl:for-each select="urn:setId">
					<b>Haigusjuhtumi nr <xsl:value-of select="@extension"/>. </b>
				</xsl:for-each>
				<xsl:value-of select="urn:code/@displayName"/> nr <xsl:value-of select="urn:id/@extension"/>
			</p>
			<hr/>
		</div>
	</xsl:template>
	<!-- /tpl:PrintPäis -->
	<!-- tpl:Päis -->
	<!--gerli muutis-->
	<xsl:template name="Päis">
		<xsl:variable name="encompassing" select="urn:componentOf/urn:encompassingEncounter"/>
		<xsl:variable name="encounter" select="$encompassing/ext:encounter"/>
		<xsl:variable name="patientRole" select="urn:recordTarget/urn:patientRole"/>
		<!-- Patsient -->
		<div class="data-block">
			<h1>
				<xsl:call-template name="Nimi">
					<xsl:with-param name="nimi" select="$patientRole/urn:patient/urn:name"/>
				</xsl:call-template>
			</h1>
			<h2 class="code">
				<xsl:value-of select="$patientRole/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]/@extension"/>
			</h2>
			<br/>
			<br/>
			<xsl:for-each select="$patientRole/urn:patient/ext:patientPerson/ext:asEmployment/ext:jobCode">
				<tr>
					<td>
						<b>Amet: </b>
						<span>
							<xsl:value-of select="@displayName"/>
						</span>
					</td>
				</tr>
			</xsl:for-each>
			<a id="show-all-hidden-link" class="right hide-in-print">
				<b class="toggle-link" status_text="Näita kõiki andmeid;Tagasi lühivaatesse">Näita kõiki andmeid</b>
			</a>
			<!-- /Patient data -->
		</div>
	</xsl:template>
	<!-- /xsl:template:Päis -->
</xsl:stylesheet>
