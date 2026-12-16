<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
	xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  	xmlns:ns="urn:hl7-org:v3"
	xmlns:urn="urn:hl7-org:v3"
	xmlns:mif="urn:hl7-org:v3/mif"
	xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
	xmlns:ext="urn:hl7-EE-DL-Ext:v1"
	xmlns:msxsl="urn:schemas-microsoft-com:xslt"
	xmlns:exsl="http://exslt.org/common"
	extension-element-prefixes="exsl">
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
						<title>TSK kaitseväeteenistuskohustuslase või tegevväelase tervisenõuetele vastavuse hindamiseks</title>
					</xsl:when>
					<xsl:when test="urn:code/@code = '86'">
						<title>TSK teenistusülesannete täitmise ja tervisekahjustuse tekkimise vahelise meditsiinilise seose tuvastamiseks</title>
					</xsl:when>
					<xsl:when test="urn:code/@code = '87'">
						<title>TSK teenistusülesannete täitmise tõttu tekkinud tervisekahjustusest põhjustatud püsiva töövõimetuse tuvastamiseks</title>
					</xsl:when>
				</xsl:choose>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
				<script type="text/javascript">
					<xsl:text disable-output-escaping="yes"><![CDATA[
					/*! jQuery v3.4.1 | (c) JS Foundation and other contributors | jquery.org/license */
!function(e,t){"use strict";"object"==typeof module&&"object"==typeof module.exports?module.exports=e.document?t(e,!0):function(e){if(!e.document)throw new Error("jQuery requires a window with a document");return t(e)}:t(e)}("undefined"!=typeof window?window:this,function(C,e){"use strict";var t=[],E=C.document,r=Object.getPrototypeOf,s=t.slice,g=t.concat,u=t.push,i=t.indexOf,n={},o=n.toString,v=n.hasOwnProperty,a=v.toString,l=a.call(Object),y={},m=function(e){return"function"==typeof e&&"number"!=typeof e.nodeType},x=function(e){return null!=e&&e===e.window},c={type:!0,src:!0,nonce:!0,noModule:!0};function b(e,t,n){var r,i,o=(n=n||E).createElement("script");if(o.text=e,t)for(r in c)(i=t[r]||t.getAttribute&&t.getAttribute(r))&&o.setAttribute(r,i);n.head.appendChild(o).parentNode.removeChild(o)}function w(e){return null==e?e+"":"object"==typeof e||"function"==typeof e?n[o.call(e)]||"object":typeof e}var f="3.4.1",k=function(e,t){return new k.fn.init(e,t)},p=/^[\s\uFEFF\xA0]+|[\s\uFEFF\xA0]+$/g;function d(e){var t=!!e&&"length"in e&&e.length,n=w(e);return!m(e)&&!x(e)&&("array"===n||0===t||"number"==typeof t&&0<t&&t-1 in e)}k.fn=k.prototype={jquery:f,constructor:k,length:0,toArray:function(){return s.call(this)},get:function(e){return null==e?s.call(this):e<0?this[e+this.length]:this[e]},pushStack:function(e){var t=k.merge(this.constructor(),e);return t.prevObject=this,t},each:function(e){return k.each(this,e)},map:function(n){return this.pushStack(k.map(this,function(e,t){return n.call(e,t,e)}))},slice:function(){return this.pushStack(s.apply(this,arguments))},first:function(){return this.eq(0)},last:function(){return this.eq(-1)},eq:function(e){var t=this.length,n=+e+(e<0?t:0);return this.pushStack(0<=n&&n<t?[this[n]]:[])},end:function(){return this.prevObject||this.constructor()},push:u,sort:t.sort,splice:t.splice},k.extend=k.fn.extend=function(){var e,t,n,r,i,o,a=arguments[0]||{},s=1,u=arguments.length,l=!1;for("boolean"==typeof a&&(l=a,a=arguments[s]||{},s++),"object"==typeof a||m(a)||(a={}),s===u&&(a=this,s--);s<u;s++)if(null!=(e=arguments[s]))for(t in e)r=e[t],"__proto__"!==t&&a!==r&&(l&&r&&(k.isPlainObject(r)||(i=Array.isArray(r)))?(n=a[t],o=i&&!Array.isArray(n)?[]:i||k.isPlainObject(n)?n:{},i=!1,a[t]=k.extend(l,o,r)):void 0!==r&&(a[t]=r));return a},k.extend({expando:"jQuery"+(f+Math.random()).replace(/\D/g,""),isReady:!0,error:function(e){throw new Error(e)},noop:function(){},isPlainObject:function(e){var t,n;return!(!e||"[object Object]"!==o.call(e))&&(!(t=r(e))||"function"==typeof(n=v.call(t,"constructor")&&t.constructor)&&a.call(n)===l)},isEmptyObject:function(e){var t;for(t in e)return!1;return!0},globalEval:function(e,t){b(e,{nonce:t&&t.nonce})},each:function(e,t){var n,r=0;if(d(e)){for(n=e.length;r<n;r++)if(!1===t.call(e[r],r,e[r]))break}else for(r in e)if(!1===t.call(e[r],r,e[r]))break;return e},trim:function(e){return null==e?"":(e+"").replace(p,"")},makeArray:function(e,t){var n=t||[];return null!=e&&(d(Object(e))?k.merge(n,"string"==typeof e?[e]:e):u.call(n,e)),n},inArray:function(e,t,n){return null==t?-1:i.call(t,e,n)},merge:function(e,t){for(var n=+t.length,r=0,i=e.length;r<n;r++)e[i++]=t[r];return e.length=i,e},grep:function(e,t,n){for(var r=[],i=0,o=e.length,a=!n;i<o;i++)!t(e[i],i)!==a&&r.push(e[i]);return r},map:function(e,t,n){var r,i,o=0,a=[];if(d(e))for(r=e.length;o<r;o++)null!=(i=t(e[o],o,n))&&a.push(i);else for(o in e)null!=(i=t(e[o],o,n))&&a.push(i);return g.apply([],a)},guid:1,support:y}),"function"==typeof Symbol&&(k.fn[Symbol.iterator]=t[Symbol.iterator]),k.each("Boolean Number String Function Array Date RegExp Object Error Symbol".split(" "),function(e,t){n["[object "+t+"]"]=t.toLowerCase()});var h=function(n){var e,d,b,o,i,h,f,g,w,u,l,T,C,a,E,v,s,c,y,k="sizzle"+1*new Date,m=n.document,S=0,r=0,p=ue(),x=ue(),N=ue(),A=ue(),D=function(e,t){return e===t&&(l=!0),0},j={}.hasOwnProperty,t=[],q=t.pop,L=t.push,H=t.push,O=t.slice,P=function(e,t){for(var n=0,r=e.length;n<r;n++)if(e[n]===t)return n;return-1},R="checked|selected|async|autofocus|autoplay|controls|defer|disabled|hidden|ismap|loop|multiple|open|readonly|required|scoped",M="[\\x20\\t\\r\\n\\f]",I="(?:\\\\.|[\\w-]|[^\0-\\xa0])+",W="\\["+M+"*("+I+")(?:"+M+"*([*^$|!~]?=)"+M+"*(?:'((?:\\\\.|[^\\\\'])*)'|\"((?:\\\\.|[^\\\\\"])*)\"|("+I+"))|)"+M+"*\\]",$=":("+I+")(?:\\((('((?:\\\\.|[^\\\\'])*)'|\"((?:\\\\.|[^\\\\\"])*)\")|((?:\\\\.|[^\\\\()[\\]]|"+W+")*)|.*)\\)|)",F=new RegExp(M+"+","g"),B=new RegExp("^"+M+"+|((?:^|[^\\\\])(?:\\\\.)*)"+M+"+$","g"),_=new RegExp("^"+M+"*,"+M+"*"),z=new RegExp("^"+M+"*([>+~]|"+M+")"+M+"*"),U=new RegExp(M+"|>"),X=new RegExp($),V=new RegExp("^"+I+"$"),G={ID:new RegExp("^#("+I+")"),CLASS:new RegExp("^\\.("+I+")"),TAG:new RegExp("^("+I+"|[*])"),ATTR:new RegExp("^"+W),PSEUDO:new RegExp("^"+$),CHILD:new RegExp("^:(only|first|last|nth|nth-last)-(child|of-type)(?:\\("+M+"*(even|odd|(([+-]|)(\\d*)n|)"+M+"*(?:([+-]|)"+M+"*(\\d+)|))"+M+"*\\)|)","i"),bool:new RegExp("^(?:"+R+")$","i"),needsContext:new RegExp("^"+M+"*[>+~]|:(even|odd|eq|gt|lt|nth|first|last)(?:\\("+M+"*((?:-\\d)?\\d*)"+M+"*\\)|)(?=[^-]|$)","i")},Y=/HTML$/i,Q=/^(?:input|select|textarea|button)$/i,J=/^h\d$/i,K=/^[^{]+\{\s*\[native \w/,Z=/^(?:#([\w-]+)|(\w+)|\.([\w-]+))$/,ee=/[+~]/,te=new RegExp("\\\\([\\da-f]{1,6}"+M+"?|("+M+")|.)","ig"),ne=function(e,t,n){var r="0x"+t-65536;return r!=r||n?t:r<0?String.fromCharCode(r+65536):String.fromCharCode(r>>10|55296,1023&r|56320)},re=/([\0-\x1f\x7f]|^-?\d)|^-$|[^\0-\x1f\x7f-\uFFFF\w-]/g,ie=function(e,t){return t?"\0"===e?"\ufffd":e.slice(0,-1)+"\\"+e.charCodeAt(e.length-1).toString(16)+" ":"\\"+e},oe=function(){T()},ae=be(function(e){return!0===e.disabled&&"fieldset"===e.nodeName.toLowerCase()},{dir:"parentNode",next:"legend"});try{H.apply(t=O.call(m.childNodes),m.childNodes),t[m.childNodes.length].nodeType}catch(e){H={apply:t.length?function(e,t){L.apply(e,O.call(t))}:function(e,t){var n=e.length,r=0;while(e[n++]=t[r++]);e.length=n-1}}}function se(t,e,n,r){var i,o,a,s,u,l,c,f=e&&e.ownerDocument,p=e?e.nodeType:9;if(n=n||[],"string"!=typeof t||!t||1!==p&&9!==p&&11!==p)return n;if(!r&&((e?e.ownerDocument||e:m)!==C&&T(e),e=e||C,E)){if(11!==p&&(u=Z.exec(t)))if(i=u[1]){if(9===p){if(!(a=e.getElementById(i)))return n;if(a.id===i)return n.push(a),n}else if(f&&(a=f.getElementById(i))&&y(e,a)&&a.id===i)return n.push(a),n}else{if(u[2])return H.apply(n,e.getElementsByTagName(t)),n;if((i=u[3])&&d.getElementsByClassName&&e.getElementsByClassName)return H.apply(n,e.getElementsByClassName(i)),n}if(d.qsa&&!A[t+" "]&&(!v||!v.test(t))&&(1!==p||"object"!==e.nodeName.toLowerCase())){if(c=t,f=e,1===p&&U.test(t)){(s=e.getAttribute("id"))?s=s.replace(re,ie):e.setAttribute("id",s=k),o=(l=h(t)).length;while(o--)l[o]="#"+s+" "+xe(l[o]);c=l.join(","),f=ee.test(t)&&ye(e.parentNode)||e}try{return H.apply(n,f.querySelectorAll(c)),n}catch(e){A(t,!0)}finally{s===k&&e.removeAttribute("id")}}}return g(t.replace(B,"$1"),e,n,r)}function ue(){var r=[];return function e(t,n){return r.push(t+" ")>b.cacheLength&&delete e[r.shift()],e[t+" "]=n}}function le(e){return e[k]=!0,e}function ce(e){var t=C.createElement("fieldset");try{return!!e(t)}catch(e){return!1}finally{t.parentNode&&t.parentNode.removeChild(t),t=null}}function fe(e,t){var n=e.split("|"),r=n.length;while(r--)b.attrHandle[n[r]]=t}function pe(e,t){var n=t&&e,r=n&&1===e.nodeType&&1===t.nodeType&&e.sourceIndex-t.sourceIndex;if(r)return r;if(n)while(n=n.nextSibling)if(n===t)return-1;return e?1:-1}function de(t){return function(e){return"input"===e.nodeName.toLowerCase()&&e.type===t}}function he(n){return function(e){var t=e.nodeName.toLowerCase();return("input"===t||"button"===t)&&e.type===n}}function ge(t){return function(e){return"form"in e?e.parentNode&&!1===e.disabled?"label"in e?"label"in e.parentNode?e.parentNode.disabled===t:e.disabled===t:e.isDisabled===t||e.isDisabled!==!t&&ae(e)===t:e.disabled===t:"label"in e&&e.disabled===t}}function ve(a){return le(function(o){return o=+o,le(function(e,t){var n,r=a([],e.length,o),i=r.length;while(i--)e[n=r[i]]&&(e[n]=!(t[n]=e[n]))})})}function ye(e){return e&&"undefined"!=typeof e.getElementsByTagName&&e}for(e in d=se.support={},i=se.isXML=function(e){var t=e.namespaceURI,n=(e.ownerDocument||e).documentElement;return!Y.test(t||n&&n.nodeName||"HTML")},T=se.setDocument=function(e){var t,n,r=e?e.ownerDocument||e:m;return r!==C&&9===r.nodeType&&r.documentElement&&(a=(C=r).documentElement,E=!i(C),m!==C&&(n=C.defaultView)&&n.top!==n&&(n.addEventListener?n.addEventListener("unload",oe,!1):n.attachEvent&&n.attachEvent("onunload",oe)),d.attributes=ce(function(e){return e.className="i",!e.getAttribute("className")}),d.getElementsByTagName=ce(function(e){return e.appendChild(C.createComment("")),!e.getElementsByTagName("*").length}),d.getElementsByClassName=K.test(C.getElementsByClassName),d.getById=ce(function(e){return a.appendChild(e).id=k,!C.getElementsByName||!C.getElementsByName(k).length}),d.getById?(b.filter.ID=function(e){var t=e.replace(te,ne);return function(e){return e.getAttribute("id")===t}},b.find.ID=function(e,t){if("undefined"!=typeof t.getElementById&&E){var n=t.getElementById(e);return n?[n]:[]}}):(b.filter.ID=function(e){var n=e.replace(te,ne);return function(e){var t="undefined"!=typeof e.getAttributeNode&&e.getAttributeNode("id");return t&&t.value===n}},b.find.ID=function(e,t){if("undefined"!=typeof t.getElementById&&E){var n,r,i,o=t.getElementById(e);if(o){if((n=o.getAttributeNode("id"))&&n.value===e)return[o];i=t.getElementsByName(e),r=0;while(o=i[r++])if((n=o.getAttributeNode("id"))&&n.value===e)return[o]}return[]}}),b.find.TAG=d.getElementsByTagName?function(e,t){return"undefined"!=typeof t.getElementsByTagName?t.getElementsByTagName(e):d.qsa?t.querySelectorAll(e):void 0}:function(e,t){var n,r=[],i=0,o=t.getElementsByTagName(e);if("*"===e){while(n=o[i++])1===n.nodeType&&r.push(n);return r}return o},b.find.CLASS=d.getElementsByClassName&&function(e,t){if("undefined"!=typeof t.getElementsByClassName&&E)return t.getElementsByClassName(e)},s=[],v=[],(d.qsa=K.test(C.querySelectorAll))&&(ce(function(e){a.appendChild(e).innerHTML="<a id='"+k+"'></a><select id='"+k+"-\r\\' msallowcapture=''><option selected=''></option></select>",e.querySelectorAll("[msallowcapture^='']").length&&v.push("[*^$]="+M+"*(?:''|\"\")"),e.querySelectorAll("[selected]").length||v.push("\\["+M+"*(?:value|"+R+")"),e.querySelectorAll("[id~="+k+"-]").length||v.push("~="),e.querySelectorAll(":checked").length||v.push(":checked"),e.querySelectorAll("a#"+k+"+*").length||v.push(".#.+[+~]")}),ce(function(e){e.innerHTML="<a href='' disabled='disabled'></a><select disabled='disabled'><option/></select>";var t=C.createElement("input");t.setAttribute("type","hidden"),e.appendChild(t).setAttribute("name","D"),e.querySelectorAll("[name=d]").length&&v.push("name"+M+"*[*^$|!~]?="),2!==e.querySelectorAll(":enabled").length&&v.push(":enabled",":disabled"),a.appendChild(e).disabled=!0,2!==e.querySelectorAll(":disabled").length&&v.push(":enabled",":disabled"),e.querySelectorAll("*,:x"),v.push(",.*:")})),(d.matchesSelector=K.test(c=a.matches||a.webkitMatchesSelector||a.mozMatchesSelector||a.oMatchesSelector||a.msMatchesSelector))&&ce(function(e){d.disconnectedMatch=c.call(e,"*"),c.call(e,"[s!='']:x"),s.push("!=",$)}),v=v.length&&new RegExp(v.join("|")),s=s.length&&new RegExp(s.join("|")),t=K.test(a.compareDocumentPosition),y=t||K.test(a.contains)?function(e,t){var n=9===e.nodeType?e.documentElement:e,r=t&&t.parentNode;return e===r||!(!r||1!==r.nodeType||!(n.contains?n.contains(r):e.compareDocumentPosition&&16&e.compareDocumentPosition(r)))}:function(e,t){if(t)while(t=t.parentNode)if(t===e)return!0;return!1},D=t?function(e,t){if(e===t)return l=!0,0;var n=!e.compareDocumentPosition-!t.compareDocumentPosition;return n||(1&(n=(e.ownerDocument||e)===(t.ownerDocument||t)?e.compareDocumentPosition(t):1)||!d.sortDetached&&t.compareDocumentPosition(e)===n?e===C||e.ownerDocument===m&&y(m,e)?-1:t===C||t.ownerDocument===m&&y(m,t)?1:u?P(u,e)-P(u,t):0:4&n?-1:1)}:function(e,t){if(e===t)return l=!0,0;var n,r=0,i=e.parentNode,o=t.parentNode,a=[e],s=[t];if(!i||!o)return e===C?-1:t===C?1:i?-1:o?1:u?P(u,e)-P(u,t):0;if(i===o)return pe(e,t);n=e;while(n=n.parentNode)a.unshift(n);n=t;while(n=n.parentNode)s.unshift(n);while(a[r]===s[r])r++;return r?pe(a[r],s[r]):a[r]===m?-1:s[r]===m?1:0}),C},se.matches=function(e,t){return se(e,null,null,t)},se.matchesSelector=function(e,t){if((e.ownerDocument||e)!==C&&T(e),d.matchesSelector&&E&&!A[t+" "]&&(!s||!s.test(t))&&(!v||!v.test(t)))try{var n=c.call(e,t);if(n||d.disconnectedMatch||e.document&&11!==e.document.nodeType)return n}catch(e){A(t,!0)}return 0<se(t,C,null,[e]).length},se.contains=function(e,t){return(e.ownerDocument||e)!==C&&T(e),y(e,t)},se.attr=function(e,t){(e.ownerDocument||e)!==C&&T(e);var n=b.attrHandle[t.toLowerCase()],r=n&&j.call(b.attrHandle,t.toLowerCase())?n(e,t,!E):void 0;return void 0!==r?r:d.attributes||!E?e.getAttribute(t):(r=e.getAttributeNode(t))&&r.specified?r.value:null},se.escape=function(e){return(e+"").replace(re,ie)},se.error=function(e){throw new Error("Syntax error, unrecognized expression: "+e)},se.uniqueSort=function(e){var t,n=[],r=0,i=0;if(l=!d.detectDuplicates,u=!d.sortStable&&e.slice(0),e.sort(D),l){while(t=e[i++])t===e[i]&&(r=n.push(i));while(r--)e.splice(n[r],1)}return u=null,e},o=se.getText=function(e){var t,n="",r=0,i=e.nodeType;if(i){if(1===i||9===i||11===i){if("string"==typeof e.textContent)return e.textContent;for(e=e.firstChild;e;e=e.nextSibling)n+=o(e)}else if(3===i||4===i)return e.nodeValue}else while(t=e[r++])n+=o(t);return n},(b=se.selectors={cacheLength:50,createPseudo:le,match:G,attrHandle:{},find:{},relative:{">":{dir:"parentNode",first:!0}," ":{dir:"parentNode"},"+":{dir:"previousSibling",first:!0},"~":{dir:"previousSibling"}},preFilter:{ATTR:function(e){return e[1]=e[1].replace(te,ne),e[3]=(e[3]||e[4]||e[5]||"").replace(te,ne),"~="===e[2]&&(e[3]=" "+e[3]+" "),e.slice(0,4)},CHILD:function(e){return e[1]=e[1].toLowerCase(),"nth"===e[1].slice(0,3)?(e[3]||se.error(e[0]),e[4]=+(e[4]?e[5]+(e[6]||1):2*("even"===e[3]||"odd"===e[3])),e[5]=+(e[7]+e[8]||"odd"===e[3])):e[3]&&se.error(e[0]),e},PSEUDO:function(e){var t,n=!e[6]&&e[2];return G.CHILD.test(e[0])?null:(e[3]?e[2]=e[4]||e[5]||"":n&&X.test(n)&&(t=h(n,!0))&&(t=n.indexOf(")",n.length-t)-n.length)&&(e[0]=e[0].slice(0,t),e[2]=n.slice(0,t)),e.slice(0,3))}},filter:{TAG:function(e){var t=e.replace(te,ne).toLowerCase();return"*"===e?function(){return!0}:function(e){return e.nodeName&&e.nodeName.toLowerCase()===t}},CLASS:function(e){var t=p[e+" "];return t||(t=new RegExp("(^|"+M+")"+e+"("+M+"|$)"))&&p(e,function(e){return t.test("string"==typeof e.className&&e.className||"undefined"!=typeof e.getAttribute&&e.getAttribute("class")||"")})},ATTR:function(n,r,i){return function(e){var t=se.attr(e,n);return null==t?"!="===r:!r||(t+="","="===r?t===i:"!="===r?t!==i:"^="===r?i&&0===t.indexOf(i):"*="===r?i&&-1<t.indexOf(i):"$="===r?i&&t.slice(-i.length)===i:"~="===r?-1<(" "+t.replace(F," ")+" ").indexOf(i):"|="===r&&(t===i||t.slice(0,i.length+1)===i+"-"))}},CHILD:function(h,e,t,g,v){var y="nth"!==h.slice(0,3),m="last"!==h.slice(-4),x="of-type"===e;return 1===g&&0===v?function(e){return!!e.parentNode}:function(e,t,n){var r,i,o,a,s,u,l=y!==m?"nextSibling":"previousSibling",c=e.parentNode,f=x&&e.nodeName.toLowerCase(),p=!n&&!x,d=!1;if(c){if(y){while(l){a=e;while(a=a[l])if(x?a.nodeName.toLowerCase()===f:1===a.nodeType)return!1;u=l="only"===h&&!u&&"nextSibling"}return!0}if(u=[m?c.firstChild:c.lastChild],m&&p){d=(s=(r=(i=(o=(a=c)[k]||(a[k]={}))[a.uniqueID]||(o[a.uniqueID]={}))[h]||[])[0]===S&&r[1])&&r[2],a=s&&c.childNodes[s];while(a=++s&&a&&a[l]||(d=s=0)||u.pop())if(1===a.nodeType&&++d&&a===e){i[h]=[S,s,d];break}}else if(p&&(d=s=(r=(i=(o=(a=e)[k]||(a[k]={}))[a.uniqueID]||(o[a.uniqueID]={}))[h]||[])[0]===S&&r[1]),!1===d)while(a=++s&&a&&a[l]||(d=s=0)||u.pop())if((x?a.nodeName.toLowerCase()===f:1===a.nodeType)&&++d&&(p&&((i=(o=a[k]||(a[k]={}))[a.uniqueID]||(o[a.uniqueID]={}))[h]=[S,d]),a===e))break;return(d-=v)===g||d%g==0&&0<=d/g}}},PSEUDO:function(e,o){var t,a=b.pseudos[e]||b.setFilters[e.toLowerCase()]||se.error("unsupported pseudo: "+e);return a[k]?a(o):1<a.length?(t=[e,e,"",o],b.setFilters.hasOwnProperty(e.toLowerCase())?le(function(e,t){var n,r=a(e,o),i=r.length;while(i--)e[n=P(e,r[i])]=!(t[n]=r[i])}):function(e){return a(e,0,t)}):a}},pseudos:{not:le(function(e){var r=[],i=[],s=f(e.replace(B,"$1"));return s[k]?le(function(e,t,n,r){var i,o=s(e,null,r,[]),a=e.length;while(a--)(i=o[a])&&(e[a]=!(t[a]=i))}):function(e,t,n){return r[0]=e,s(r,null,n,i),r[0]=null,!i.pop()}}),has:le(function(t){return function(e){return 0<se(t,e).length}}),contains:le(function(t){return t=t.replace(te,ne),function(e){return-1<(e.textContent||o(e)).indexOf(t)}}),lang:le(function(n){return V.test(n||"")||se.error("unsupported lang: "+n),n=n.replace(te,ne).toLowerCase(),function(e){var t;do{if(t=E?e.lang:e.getAttribute("xml:lang")||e.getAttribute("lang"))return(t=t.toLowerCase())===n||0===t.indexOf(n+"-")}while((e=e.parentNode)&&1===e.nodeType);return!1}}),target:function(e){var t=n.location&&n.location.hash;return t&&t.slice(1)===e.id},root:function(e){return e===a},focus:function(e){return e===C.activeElement&&(!C.hasFocus||C.hasFocus())&&!!(e.type||e.href||~e.tabIndex)},enabled:ge(!1),disabled:ge(!0),checked:function(e){var t=e.nodeName.toLowerCase();return"input"===t&&!!e.checked||"option"===t&&!!e.selected},selected:function(e){return e.parentNode&&e.parentNode.selectedIndex,!0===e.selected},empty:function(e){for(e=e.firstChild;e;e=e.nextSibling)if(e.nodeType<6)return!1;return!0},parent:function(e){return!b.pseudos.empty(e)},header:function(e){return J.test(e.nodeName)},input:function(e){return Q.test(e.nodeName)},button:function(e){var t=e.nodeName.toLowerCase();return"input"===t&&"button"===e.type||"button"===t},text:function(e){var t;return"input"===e.nodeName.toLowerCase()&&"text"===e.type&&(null==(t=e.getAttribute("type"))||"text"===t.toLowerCase())},first:ve(function(){return[0]}),last:ve(function(e,t){return[t-1]}),eq:ve(function(e,t,n){return[n<0?n+t:n]}),even:ve(function(e,t){for(var n=0;n<t;n+=2)e.push(n);return e}),odd:ve(function(e,t){for(var n=1;n<t;n+=2)e.push(n);return e}),lt:ve(function(e,t,n){for(var r=n<0?n+t:t<n?t:n;0<=--r;)e.push(r);return e}),gt:ve(function(e,t,n){for(var r=n<0?n+t:n;++r<t;)e.push(r);return e})}}).pseudos.nth=b.pseudos.eq,{radio:!0,checkbox:!0,file:!0,password:!0,image:!0})b.pseudos[e]=de(e);for(e in{submit:!0,reset:!0})b.pseudos[e]=he(e);function me(){}function xe(e){for(var t=0,n=e.length,r="";t<n;t++)r+=e[t].value;return r}function be(s,e,t){var u=e.dir,l=e.next,c=l||u,f=t&&"parentNode"===c,p=r++;return e.first?function(e,t,n){while(e=e[u])if(1===e.nodeType||f)return s(e,t,n);return!1}:function(e,t,n){var r,i,o,a=[S,p];if(n){while(e=e[u])if((1===e.nodeType||f)&&s(e,t,n))return!0}else while(e=e[u])if(1===e.nodeType||f)if(i=(o=e[k]||(e[k]={}))[e.uniqueID]||(o[e.uniqueID]={}),l&&l===e.nodeName.toLowerCase())e=e[u]||e;else{if((r=i[c])&&r[0]===S&&r[1]===p)return a[2]=r[2];if((i[c]=a)[2]=s(e,t,n))return!0}return!1}}function we(i){return 1<i.length?function(e,t,n){var r=i.length;while(r--)if(!i[r](e,t,n))return!1;return!0}:i[0]}function Te(e,t,n,r,i){for(var o,a=[],s=0,u=e.length,l=null!=t;s<u;s++)(o=e[s])&&(n&&!n(o,r,i)||(a.push(o),l&&t.push(s)));return a}function Ce(d,h,g,v,y,e){return v&&!v[k]&&(v=Ce(v)),y&&!y[k]&&(y=Ce(y,e)),le(function(e,t,n,r){var i,o,a,s=[],u=[],l=t.length,c=e||function(e,t,n){for(var r=0,i=t.length;r<i;r++)se(e,t[r],n);return n}(h||"*",n.nodeType?[n]:n,[]),f=!d||!e&&h?c:Te(c,s,d,n,r),p=g?y||(e?d:l||v)?[]:t:f;if(g&&g(f,p,n,r),v){i=Te(p,u),v(i,[],n,r),o=i.length;while(o--)(a=i[o])&&(p[u[o]]=!(f[u[o]]=a))}if(e){if(y||d){if(y){i=[],o=p.length;while(o--)(a=p[o])&&i.push(f[o]=a);y(null,p=[],i,r)}o=p.length;while(o--)(a=p[o])&&-1<(i=y?P(e,a):s[o])&&(e[i]=!(t[i]=a))}}else p=Te(p===t?p.splice(l,p.length):p),y?y(null,t,p,r):H.apply(t,p)})}function Ee(e){for(var i,t,n,r=e.length,o=b.relative[e[0].type],a=o||b.relative[" "],s=o?1:0,u=be(function(e){return e===i},a,!0),l=be(function(e){return-1<P(i,e)},a,!0),c=[function(e,t,n){var r=!o&&(n||t!==w)||((i=t).nodeType?u(e,t,n):l(e,t,n));return i=null,r}];s<r;s++)if(t=b.relative[e[s].type])c=[be(we(c),t)];else{if((t=b.filter[e[s].type].apply(null,e[s].matches))[k]){for(n=++s;n<r;n++)if(b.relative[e[n].type])break;return Ce(1<s&&we(c),1<s&&xe(e.slice(0,s-1).concat({value:" "===e[s-2].type?"*":""})).replace(B,"$1"),t,s<n&&Ee(e.slice(s,n)),n<r&&Ee(e=e.slice(n)),n<r&&xe(e))}c.push(t)}return we(c)}return me.prototype=b.filters=b.pseudos,b.setFilters=new me,h=se.tokenize=function(e,t){var n,r,i,o,a,s,u,l=x[e+" "];if(l)return t?0:l.slice(0);a=e,s=[],u=b.preFilter;while(a){for(o in n&&!(r=_.exec(a))||(r&&(a=a.slice(r[0].length)||a),s.push(i=[])),n=!1,(r=z.exec(a))&&(n=r.shift(),i.push({value:n,type:r[0].replace(B," ")}),a=a.slice(n.length)),b.filter)!(r=G[o].exec(a))||u[o]&&!(r=u[o](r))||(n=r.shift(),i.push({value:n,type:o,matches:r}),a=a.slice(n.length));if(!n)break}return t?a.length:a?se.error(e):x(e,s).slice(0)},f=se.compile=function(e,t){var n,v,y,m,x,r,i=[],o=[],a=N[e+" "];if(!a){t||(t=h(e)),n=t.length;while(n--)(a=Ee(t[n]))[k]?i.push(a):o.push(a);(a=N(e,(v=o,m=0<(y=i).length,x=0<v.length,r=function(e,t,n,r,i){var o,a,s,u=0,l="0",c=e&&[],f=[],p=w,d=e||x&&b.find.TAG("*",i),h=S+=null==p?1:Math.random()||.1,g=d.length;for(i&&(w=t===C||t||i);l!==g&&null!=(o=d[l]);l++){if(x&&o){a=0,t||o.ownerDocument===C||(T(o),n=!E);while(s=v[a++])if(s(o,t||C,n)){r.push(o);break}i&&(S=h)}m&&((o=!s&&o)&&u--,e&&c.push(o))}if(u+=l,m&&l!==u){a=0;while(s=y[a++])s(c,f,t,n);if(e){if(0<u)while(l--)c[l]||f[l]||(f[l]=q.call(r));f=Te(f)}H.apply(r,f),i&&!e&&0<f.length&&1<u+y.length&&se.uniqueSort(r)}return i&&(S=h,w=p),c},m?le(r):r))).selector=e}return a},g=se.select=function(e,t,n,r){var i,o,a,s,u,l="function"==typeof e&&e,c=!r&&h(e=l.selector||e);if(n=n||[],1===c.length){if(2<(o=c[0]=c[0].slice(0)).length&&"ID"===(a=o[0]).type&&9===t.nodeType&&E&&b.relative[o[1].type]){if(!(t=(b.find.ID(a.matches[0].replace(te,ne),t)||[])[0]))return n;l&&(t=t.parentNode),e=e.slice(o.shift().value.length)}i=G.needsContext.test(e)?0:o.length;while(i--){if(a=o[i],b.relative[s=a.type])break;if((u=b.find[s])&&(r=u(a.matches[0].replace(te,ne),ee.test(o[0].type)&&ye(t.parentNode)||t))){if(o.splice(i,1),!(e=r.length&&xe(o)))return H.apply(n,r),n;break}}}return(l||f(e,c))(r,t,!E,n,!t||ee.test(e)&&ye(t.parentNode)||t),n},d.sortStable=k.split("").sort(D).join("")===k,d.detectDuplicates=!!l,T(),d.sortDetached=ce(function(e){return 1&e.compareDocumentPosition(C.createElement("fieldset"))}),ce(function(e){return e.innerHTML="<a href='#'></a>","#"===e.firstChild.getAttribute("href")})||fe("type|href|height|width",function(e,t,n){if(!n)return e.getAttribute(t,"type"===t.toLowerCase()?1:2)}),d.attributes&&ce(function(e){return e.innerHTML="<input/>",e.firstChild.setAttribute("value",""),""===e.firstChild.getAttribute("value")})||fe("value",function(e,t,n){if(!n&&"input"===e.nodeName.toLowerCase())return e.defaultValue}),ce(function(e){return null==e.getAttribute("disabled")})||fe(R,function(e,t,n){var r;if(!n)return!0===e[t]?t.toLowerCase():(r=e.getAttributeNode(t))&&r.specified?r.value:null}),se}(C);k.find=h,k.expr=h.selectors,k.expr[":"]=k.expr.pseudos,k.uniqueSort=k.unique=h.uniqueSort,k.text=h.getText,k.isXMLDoc=h.isXML,k.contains=h.contains,k.escapeSelector=h.escape;var T=function(e,t,n){var r=[],i=void 0!==n;while((e=e[t])&&9!==e.nodeType)if(1===e.nodeType){if(i&&k(e).is(n))break;r.push(e)}return r},S=function(e,t){for(var n=[];e;e=e.nextSibling)1===e.nodeType&&e!==t&&n.push(e);return n},N=k.expr.match.needsContext;function A(e,t){return e.nodeName&&e.nodeName.toLowerCase()===t.toLowerCase()}var D=/^<([a-z][^\/\0>:\x20\t\r\n\f]*)[\x20\t\r\n\f]*\/?>(?:<\/\1>|)$/i;function j(e,n,r){return m(n)?k.grep(e,function(e,t){return!!n.call(e,t,e)!==r}):n.nodeType?k.grep(e,function(e){return e===n!==r}):"string"!=typeof n?k.grep(e,function(e){return-1<i.call(n,e)!==r}):k.filter(n,e,r)}k.filter=function(e,t,n){var r=t[0];return n&&(e=":not("+e+")"),1===t.length&&1===r.nodeType?k.find.matchesSelector(r,e)?[r]:[]:k.find.matches(e,k.grep(t,function(e){return 1===e.nodeType}))},k.fn.extend({find:function(e){var t,n,r=this.length,i=this;if("string"!=typeof e)return this.pushStack(k(e).filter(function(){for(t=0;t<r;t++)if(k.contains(i[t],this))return!0}));for(n=this.pushStack([]),t=0;t<r;t++)k.find(e,i[t],n);return 1<r?k.uniqueSort(n):n},filter:function(e){return this.pushStack(j(this,e||[],!1))},not:function(e){return this.pushStack(j(this,e||[],!0))},is:function(e){return!!j(this,"string"==typeof e&&N.test(e)?k(e):e||[],!1).length}});var q,L=/^(?:\s*(<[\w\W]+>)[^>]*|#([\w-]+))$/;(k.fn.init=function(e,t,n){var r,i;if(!e)return this;if(n=n||q,"string"==typeof e){if(!(r="<"===e[0]&&">"===e[e.length-1]&&3<=e.length?[null,e,null]:L.exec(e))||!r[1]&&t)return!t||t.jquery?(t||n).find(e):this.constructor(t).find(e);if(r[1]){if(t=t instanceof k?t[0]:t,k.merge(this,k.parseHTML(r[1],t&&t.nodeType?t.ownerDocument||t:E,!0)),D.test(r[1])&&k.isPlainObject(t))for(r in t)m(this[r])?this[r](t[r]):this.attr(r,t[r]);return this}return(i=E.getElementById(r[2]))&&(this[0]=i,this.length=1),this}return e.nodeType?(this[0]=e,this.length=1,this):m(e)?void 0!==n.ready?n.ready(e):e(k):k.makeArray(e,this)}).prototype=k.fn,q=k(E);var H=/^(?:parents|prev(?:Until|All))/,O={children:!0,contents:!0,next:!0,prev:!0};function P(e,t){while((e=e[t])&&1!==e.nodeType);return e}k.fn.extend({has:function(e){var t=k(e,this),n=t.length;return this.filter(function(){for(var e=0;e<n;e++)if(k.contains(this,t[e]))return!0})},closest:function(e,t){var n,r=0,i=this.length,o=[],a="string"!=typeof e&&k(e);if(!N.test(e))for(;r<i;r++)for(n=this[r];n&&n!==t;n=n.parentNode)if(n.nodeType<11&&(a?-1<a.index(n):1===n.nodeType&&k.find.matchesSelector(n,e))){o.push(n);break}return this.pushStack(1<o.length?k.uniqueSort(o):o)},index:function(e){return e?"string"==typeof e?i.call(k(e),this[0]):i.call(this,e.jquery?e[0]:e):this[0]&&this[0].parentNode?this.first().prevAll().length:-1},add:function(e,t){return this.pushStack(k.uniqueSort(k.merge(this.get(),k(e,t))))},addBack:function(e){return this.add(null==e?this.prevObject:this.prevObject.filter(e))}}),k.each({parent:function(e){var t=e.parentNode;return t&&11!==t.nodeType?t:null},parents:function(e){return T(e,"parentNode")},parentsUntil:function(e,t,n){return T(e,"parentNode",n)},next:function(e){return P(e,"nextSibling")},prev:function(e){return P(e,"previousSibling")},nextAll:function(e){return T(e,"nextSibling")},prevAll:function(e){return T(e,"previousSibling")},nextUntil:function(e,t,n){return T(e,"nextSibling",n)},prevUntil:function(e,t,n){return T(e,"previousSibling",n)},siblings:function(e){return S((e.parentNode||{}).firstChild,e)},children:function(e){return S(e.firstChild)},contents:function(e){return"undefined"!=typeof e.contentDocument?e.contentDocument:(A(e,"template")&&(e=e.content||e),k.merge([],e.childNodes))}},function(r,i){k.fn[r]=function(e,t){var n=k.map(this,i,e);return"Until"!==r.slice(-5)&&(t=e),t&&"string"==typeof t&&(n=k.filter(t,n)),1<this.length&&(O[r]||k.uniqueSort(n),H.test(r)&&n.reverse()),this.pushStack(n)}});var R=/[^\x20\t\r\n\f]+/g;function M(e){return e}function I(e){throw e}function W(e,t,n,r){var i;try{e&&m(i=e.promise)?i.call(e).done(t).fail(n):e&&m(i=e.then)?i.call(e,t,n):t.apply(void 0,[e].slice(r))}catch(e){n.apply(void 0,[e])}}k.Callbacks=function(r){var e,n;r="string"==typeof r?(e=r,n={},k.each(e.match(R)||[],function(e,t){n[t]=!0}),n):k.extend({},r);var i,t,o,a,s=[],u=[],l=-1,c=function(){for(a=a||r.once,o=i=!0;u.length;l=-1){t=u.shift();while(++l<s.length)!1===s[l].apply(t[0],t[1])&&r.stopOnFalse&&(l=s.length,t=!1)}r.memory||(t=!1),i=!1,a&&(s=t?[]:"")},f={add:function(){return s&&(t&&!i&&(l=s.length-1,u.push(t)),function n(e){k.each(e,function(e,t){m(t)?r.unique&&f.has(t)||s.push(t):t&&t.length&&"string"!==w(t)&&n(t)})}(arguments),t&&!i&&c()),this},remove:function(){return k.each(arguments,function(e,t){var n;while(-1<(n=k.inArray(t,s,n)))s.splice(n,1),n<=l&&l--}),this},has:function(e){return e?-1<k.inArray(e,s):0<s.length},empty:function(){return s&&(s=[]),this},disable:function(){return a=u=[],s=t="",this},disabled:function(){return!s},lock:function(){return a=u=[],t||i||(s=t=""),this},locked:function(){return!!a},fireWith:function(e,t){return a||(t=[e,(t=t||[]).slice?t.slice():t],u.push(t),i||c()),this},fire:function(){return f.fireWith(this,arguments),this},fired:function(){return!!o}};return f},k.extend({Deferred:function(e){var o=[["notify","progress",k.Callbacks("memory"),k.Callbacks("memory"),2],["resolve","done",k.Callbacks("once memory"),k.Callbacks("once memory"),0,"resolved"],["reject","fail",k.Callbacks("once memory"),k.Callbacks("once memory"),1,"rejected"]],i="pending",a={state:function(){return i},always:function(){return s.done(arguments).fail(arguments),this},"catch":function(e){return a.then(null,e)},pipe:function(){var i=arguments;return k.Deferred(function(r){k.each(o,function(e,t){var n=m(i[t[4]])&&i[t[4]];s[t[1]](function(){var e=n&&n.apply(this,arguments);e&&m(e.promise)?e.promise().progress(r.notify).done(r.resolve).fail(r.reject):r[t[0]+"With"](this,n?[e]:arguments)})}),i=null}).promise()},then:function(t,n,r){var u=0;function l(i,o,a,s){return function(){var n=this,r=arguments,e=function(){var e,t;if(!(i<u)){if((e=a.apply(n,r))===o.promise())throw new TypeError("Thenable self-resolution");t=e&&("object"==typeof e||"function"==typeof e)&&e.then,m(t)?s?t.call(e,l(u,o,M,s),l(u,o,I,s)):(u++,t.call(e,l(u,o,M,s),l(u,o,I,s),l(u,o,M,o.notifyWith))):(a!==M&&(n=void 0,r=[e]),(s||o.resolveWith)(n,r))}},t=s?e:function(){try{e()}catch(e){k.Deferred.exceptionHook&&k.Deferred.exceptionHook(e,t.stackTrace),u<=i+1&&(a!==I&&(n=void 0,r=[e]),o.rejectWith(n,r))}};i?t():(k.Deferred.getStackHook&&(t.stackTrace=k.Deferred.getStackHook()),C.setTimeout(t))}}return k.Deferred(function(e){o[0][3].add(l(0,e,m(r)?r:M,e.notifyWith)),o[1][3].add(l(0,e,m(t)?t:M)),o[2][3].add(l(0,e,m(n)?n:I))}).promise()},promise:function(e){return null!=e?k.extend(e,a):a}},s={};return k.each(o,function(e,t){var n=t[2],r=t[5];a[t[1]]=n.add,r&&n.add(function(){i=r},o[3-e][2].disable,o[3-e][3].disable,o[0][2].lock,o[0][3].lock),n.add(t[3].fire),s[t[0]]=function(){return s[t[0]+"With"](this===s?void 0:this,arguments),this},s[t[0]+"With"]=n.fireWith}),a.promise(s),e&&e.call(s,s),s},when:function(e){var n=arguments.length,t=n,r=Array(t),i=s.call(arguments),o=k.Deferred(),a=function(t){return function(e){r[t]=this,i[t]=1<arguments.length?s.call(arguments):e,--n||o.resolveWith(r,i)}};if(n<=1&&(W(e,o.done(a(t)).resolve,o.reject,!n),"pending"===o.state()||m(i[t]&&i[t].then)))return o.then();while(t--)W(i[t],a(t),o.reject);return o.promise()}});var $=/^(Eval|Internal|Range|Reference|Syntax|Type|URI)Error$/;k.Deferred.exceptionHook=function(e,t){C.console&&C.console.warn&&e&&$.test(e.name)&&C.console.warn("jQuery.Deferred exception: "+e.message,e.stack,t)},k.readyException=function(e){C.setTimeout(function(){throw e})};var F=k.Deferred();function B(){E.removeEventListener("DOMContentLoaded",B),C.removeEventListener("load",B),k.ready()}k.fn.ready=function(e){return F.then(e)["catch"](function(e){k.readyException(e)}),this},k.extend({isReady:!1,readyWait:1,ready:function(e){(!0===e?--k.readyWait:k.isReady)||(k.isReady=!0)!==e&&0<--k.readyWait||F.resolveWith(E,[k])}}),k.ready.then=F.then,"complete"===E.readyState||"loading"!==E.readyState&&!E.documentElement.doScroll?C.setTimeout(k.ready):(E.addEventListener("DOMContentLoaded",B),C.addEventListener("load",B));var _=function(e,t,n,r,i,o,a){var s=0,u=e.length,l=null==n;if("object"===w(n))for(s in i=!0,n)_(e,t,s,n[s],!0,o,a);else if(void 0!==r&&(i=!0,m(r)||(a=!0),l&&(a?(t.call(e,r),t=null):(l=t,t=function(e,t,n){return l.call(k(e),n)})),t))for(;s<u;s++)t(e[s],n,a?r:r.call(e[s],s,t(e[s],n)));return i?e:l?t.call(e):u?t(e[0],n):o},z=/^-ms-/,U=/-([a-z])/g;function X(e,t){return t.toUpperCase()}function V(e){return e.replace(z,"ms-").replace(U,X)}var G=function(e){return 1===e.nodeType||9===e.nodeType||!+e.nodeType};function Y(){this.expando=k.expando+Y.uid++}Y.uid=1,Y.prototype={cache:function(e){var t=e[this.expando];return t||(t={},G(e)&&(e.nodeType?e[this.expando]=t:Object.defineProperty(e,this.expando,{value:t,configurable:!0}))),t},set:function(e,t,n){var r,i=this.cache(e);if("string"==typeof t)i[V(t)]=n;else for(r in t)i[V(r)]=t[r];return i},get:function(e,t){return void 0===t?this.cache(e):e[this.expando]&&e[this.expando][V(t)]},access:function(e,t,n){return void 0===t||t&&"string"==typeof t&&void 0===n?this.get(e,t):(this.set(e,t,n),void 0!==n?n:t)},remove:function(e,t){var n,r=e[this.expando];if(void 0!==r){if(void 0!==t){n=(t=Array.isArray(t)?t.map(V):(t=V(t))in r?[t]:t.match(R)||[]).length;while(n--)delete r[t[n]]}(void 0===t||k.isEmptyObject(r))&&(e.nodeType?e[this.expando]=void 0:delete e[this.expando])}},hasData:function(e){var t=e[this.expando];return void 0!==t&&!k.isEmptyObject(t)}};var Q=new Y,J=new Y,K=/^(?:\{[\w\W]*\}|\[[\w\W]*\])$/,Z=/[A-Z]/g;function ee(e,t,n){var r,i;if(void 0===n&&1===e.nodeType)if(r="data-"+t.replace(Z,"-$&").toLowerCase(),"string"==typeof(n=e.getAttribute(r))){try{n="true"===(i=n)||"false"!==i&&("null"===i?null:i===+i+""?+i:K.test(i)?JSON.parse(i):i)}catch(e){}J.set(e,t,n)}else n=void 0;return n}k.extend({hasData:function(e){return J.hasData(e)||Q.hasData(e)},data:function(e,t,n){return J.access(e,t,n)},removeData:function(e,t){J.remove(e,t)},_data:function(e,t,n){return Q.access(e,t,n)},_removeData:function(e,t){Q.remove(e,t)}}),k.fn.extend({data:function(n,e){var t,r,i,o=this[0],a=o&&o.attributes;if(void 0===n){if(this.length&&(i=J.get(o),1===o.nodeType&&!Q.get(o,"hasDataAttrs"))){t=a.length;while(t--)a[t]&&0===(r=a[t].name).indexOf("data-")&&(r=V(r.slice(5)),ee(o,r,i[r]));Q.set(o,"hasDataAttrs",!0)}return i}return"object"==typeof n?this.each(function(){J.set(this,n)}):_(this,function(e){var t;if(o&&void 0===e)return void 0!==(t=J.get(o,n))?t:void 0!==(t=ee(o,n))?t:void 0;this.each(function(){J.set(this,n,e)})},null,e,1<arguments.length,null,!0)},removeData:function(e){return this.each(function(){J.remove(this,e)})}}),k.extend({queue:function(e,t,n){var r;if(e)return t=(t||"fx")+"queue",r=Q.get(e,t),n&&(!r||Array.isArray(n)?r=Q.access(e,t,k.makeArray(n)):r.push(n)),r||[]},dequeue:function(e,t){t=t||"fx";var n=k.queue(e,t),r=n.length,i=n.shift(),o=k._queueHooks(e,t);"inprogress"===i&&(i=n.shift(),r--),i&&("fx"===t&&n.unshift("inprogress"),delete o.stop,i.call(e,function(){k.dequeue(e,t)},o)),!r&&o&&o.empty.fire()},_queueHooks:function(e,t){var n=t+"queueHooks";return Q.get(e,n)||Q.access(e,n,{empty:k.Callbacks("once memory").add(function(){Q.remove(e,[t+"queue",n])})})}}),k.fn.extend({queue:function(t,n){var e=2;return"string"!=typeof t&&(n=t,t="fx",e--),arguments.length<e?k.queue(this[0],t):void 0===n?this:this.each(function(){var e=k.queue(this,t,n);k._queueHooks(this,t),"fx"===t&&"inprogress"!==e[0]&&k.dequeue(this,t)})},dequeue:function(e){return this.each(function(){k.dequeue(this,e)})},clearQueue:function(e){return this.queue(e||"fx",[])},promise:function(e,t){var n,r=1,i=k.Deferred(),o=this,a=this.length,s=function(){--r||i.resolveWith(o,[o])};"string"!=typeof e&&(t=e,e=void 0),e=e||"fx";while(a--)(n=Q.get(o[a],e+"queueHooks"))&&n.empty&&(r++,n.empty.add(s));return s(),i.promise(t)}});var te=/[+-]?(?:\d*\.|)\d+(?:[eE][+-]?\d+|)/.source,ne=new RegExp("^(?:([+-])=|)("+te+")([a-z%]*)$","i"),re=["Top","Right","Bottom","Left"],ie=E.documentElement,oe=function(e){return k.contains(e.ownerDocument,e)},ae={composed:!0};ie.getRootNode&&(oe=function(e){return k.contains(e.ownerDocument,e)||e.getRootNode(ae)===e.ownerDocument});var se=function(e,t){return"none"===(e=t||e).style.display||""===e.style.display&&oe(e)&&"none"===k.css(e,"display")},ue=function(e,t,n,r){var i,o,a={};for(o in t)a[o]=e.style[o],e.style[o]=t[o];for(o in i=n.apply(e,r||[]),t)e.style[o]=a[o];return i};function le(e,t,n,r){var i,o,a=20,s=r?function(){return r.cur()}:function(){return k.css(e,t,"")},u=s(),l=n&&n[3]||(k.cssNumber[t]?"":"px"),c=e.nodeType&&(k.cssNumber[t]||"px"!==l&&+u)&&ne.exec(k.css(e,t));if(c&&c[3]!==l){u/=2,l=l||c[3],c=+u||1;while(a--)k.style(e,t,c+l),(1-o)*(1-(o=s()/u||.5))<=0&&(a=0),c/=o;c*=2,k.style(e,t,c+l),n=n||[]}return n&&(c=+c||+u||0,i=n[1]?c+(n[1]+1)*n[2]:+n[2],r&&(r.unit=l,r.start=c,r.end=i)),i}var ce={};function fe(e,t){for(var n,r,i,o,a,s,u,l=[],c=0,f=e.length;c<f;c++)(r=e[c]).style&&(n=r.style.display,t?("none"===n&&(l[c]=Q.get(r,"display")||null,l[c]||(r.style.display="")),""===r.style.display&&se(r)&&(l[c]=(u=a=o=void 0,a=(i=r).ownerDocument,s=i.nodeName,(u=ce[s])||(o=a.body.appendChild(a.createElement(s)),u=k.css(o,"display"),o.parentNode.removeChild(o),"none"===u&&(u="block"),ce[s]=u)))):"none"!==n&&(l[c]="none",Q.set(r,"display",n)));for(c=0;c<f;c++)null!=l[c]&&(e[c].style.display=l[c]);return e}k.fn.extend({show:function(){return fe(this,!0)},hide:function(){return fe(this)},toggle:function(e){return"boolean"==typeof e?e?this.show():this.hide():this.each(function(){se(this)?k(this).show():k(this).hide()})}});var pe=/^(?:checkbox|radio)$/i,de=/<([a-z][^\/\0>\x20\t\r\n\f]*)/i,he=/^$|^module$|\/(?:java|ecma)script/i,ge={option:[1,"<select multiple='multiple'>","</select>"],thead:[1,"<table>","</table>"],col:[2,"<table><colgroup>","</colgroup></table>"],tr:[2,"<table><tbody>","</tbody></table>"],td:[3,"<table><tbody><tr>","</tr></tbody></table>"],_default:[0,"",""]};function ve(e,t){var n;return n="undefined"!=typeof e.getElementsByTagName?e.getElementsByTagName(t||"*"):"undefined"!=typeof e.querySelectorAll?e.querySelectorAll(t||"*"):[],void 0===t||t&&A(e,t)?k.merge([e],n):n}function ye(e,t){for(var n=0,r=e.length;n<r;n++)Q.set(e[n],"globalEval",!t||Q.get(t[n],"globalEval"))}ge.optgroup=ge.option,ge.tbody=ge.tfoot=ge.colgroup=ge.caption=ge.thead,ge.th=ge.td;var me,xe,be=/<|&#?\w+;/;function we(e,t,n,r,i){for(var o,a,s,u,l,c,f=t.createDocumentFragment(),p=[],d=0,h=e.length;d<h;d++)if((o=e[d])||0===o)if("object"===w(o))k.merge(p,o.nodeType?[o]:o);else if(be.test(o)){a=a||f.appendChild(t.createElement("div")),s=(de.exec(o)||["",""])[1].toLowerCase(),u=ge[s]||ge._default,a.innerHTML=u[1]+k.htmlPrefilter(o)+u[2],c=u[0];while(c--)a=a.lastChild;k.merge(p,a.childNodes),(a=f.firstChild).textContent=""}else p.push(t.createTextNode(o));f.textContent="",d=0;while(o=p[d++])if(r&&-1<k.inArray(o,r))i&&i.push(o);else if(l=oe(o),a=ve(f.appendChild(o),"script"),l&&ye(a),n){c=0;while(o=a[c++])he.test(o.type||"")&&n.push(o)}return f}me=E.createDocumentFragment().appendChild(E.createElement("div")),(xe=E.createElement("input")).setAttribute("type","radio"),xe.setAttribute("checked","checked"),xe.setAttribute("name","t"),me.appendChild(xe),y.checkClone=me.cloneNode(!0).cloneNode(!0).lastChild.checked,me.innerHTML="<textarea>x</textarea>",y.noCloneChecked=!!me.cloneNode(!0).lastChild.defaultValue;var Te=/^key/,Ce=/^(?:mouse|pointer|contextmenu|drag|drop)|click/,Ee=/^([^.]*)(?:\.(.+)|)/;function ke(){return!0}function Se(){return!1}function Ne(e,t){return e===function(){try{return E.activeElement}catch(e){}}()==("focus"===t)}function Ae(e,t,n,r,i,o){var a,s;if("object"==typeof t){for(s in"string"!=typeof n&&(r=r||n,n=void 0),t)Ae(e,s,n,r,t[s],o);return e}if(null==r&&null==i?(i=n,r=n=void 0):null==i&&("string"==typeof n?(i=r,r=void 0):(i=r,r=n,n=void 0)),!1===i)i=Se;else if(!i)return e;return 1===o&&(a=i,(i=function(e){return k().off(e),a.apply(this,arguments)}).guid=a.guid||(a.guid=k.guid++)),e.each(function(){k.event.add(this,t,i,r,n)})}function De(e,i,o){o?(Q.set(e,i,!1),k.event.add(e,i,{namespace:!1,handler:function(e){var t,n,r=Q.get(this,i);if(1&e.isTrigger&&this[i]){if(r.length)(k.event.special[i]||{}).delegateType&&e.stopPropagation();else if(r=s.call(arguments),Q.set(this,i,r),t=o(this,i),this[i](),r!==(n=Q.get(this,i))||t?Q.set(this,i,!1):n={},r!==n)return e.stopImmediatePropagation(),e.preventDefault(),n.value}else r.length&&(Q.set(this,i,{value:k.event.trigger(k.extend(r[0],k.Event.prototype),r.slice(1),this)}),e.stopImmediatePropagation())}})):void 0===Q.get(e,i)&&k.event.add(e,i,ke)}k.event={global:{},add:function(t,e,n,r,i){var o,a,s,u,l,c,f,p,d,h,g,v=Q.get(t);if(v){n.handler&&(n=(o=n).handler,i=o.selector),i&&k.find.matchesSelector(ie,i),n.guid||(n.guid=k.guid++),(u=v.events)||(u=v.events={}),(a=v.handle)||(a=v.handle=function(e){return"undefined"!=typeof k&&k.event.triggered!==e.type?k.event.dispatch.apply(t,arguments):void 0}),l=(e=(e||"").match(R)||[""]).length;while(l--)d=g=(s=Ee.exec(e[l])||[])[1],h=(s[2]||"").split(".").sort(),d&&(f=k.event.special[d]||{},d=(i?f.delegateType:f.bindType)||d,f=k.event.special[d]||{},c=k.extend({type:d,origType:g,data:r,handler:n,guid:n.guid,selector:i,needsContext:i&&k.expr.match.needsContext.test(i),namespace:h.join(".")},o),(p=u[d])||((p=u[d]=[]).delegateCount=0,f.setup&&!1!==f.setup.call(t,r,h,a)||t.addEventListener&&t.addEventListener(d,a)),f.add&&(f.add.call(t,c),c.handler.guid||(c.handler.guid=n.guid)),i?p.splice(p.delegateCount++,0,c):p.push(c),k.event.global[d]=!0)}},remove:function(e,t,n,r,i){var o,a,s,u,l,c,f,p,d,h,g,v=Q.hasData(e)&&Q.get(e);if(v&&(u=v.events)){l=(t=(t||"").match(R)||[""]).length;while(l--)if(d=g=(s=Ee.exec(t[l])||[])[1],h=(s[2]||"").split(".").sort(),d){f=k.event.special[d]||{},p=u[d=(r?f.delegateType:f.bindType)||d]||[],s=s[2]&&new RegExp("(^|\\.)"+h.join("\\.(?:.*\\.|)")+"(\\.|$)"),a=o=p.length;while(o--)c=p[o],!i&&g!==c.origType||n&&n.guid!==c.guid||s&&!s.test(c.namespace)||r&&r!==c.selector&&("**"!==r||!c.selector)||(p.splice(o,1),c.selector&&p.delegateCount--,f.remove&&f.remove.call(e,c));a&&!p.length&&(f.teardown&&!1!==f.teardown.call(e,h,v.handle)||k.removeEvent(e,d,v.handle),delete u[d])}else for(d in u)k.event.remove(e,d+t[l],n,r,!0);k.isEmptyObject(u)&&Q.remove(e,"handle events")}},dispatch:function(e){var t,n,r,i,o,a,s=k.event.fix(e),u=new Array(arguments.length),l=(Q.get(this,"events")||{})[s.type]||[],c=k.event.special[s.type]||{};for(u[0]=s,t=1;t<arguments.length;t++)u[t]=arguments[t];if(s.delegateTarget=this,!c.preDispatch||!1!==c.preDispatch.call(this,s)){a=k.event.handlers.call(this,s,l),t=0;while((i=a[t++])&&!s.isPropagationStopped()){s.currentTarget=i.elem,n=0;while((o=i.handlers[n++])&&!s.isImmediatePropagationStopped())s.rnamespace&&!1!==o.namespace&&!s.rnamespace.test(o.namespace)||(s.handleObj=o,s.data=o.data,void 0!==(r=((k.event.special[o.origType]||{}).handle||o.handler).apply(i.elem,u))&&!1===(s.result=r)&&(s.preventDefault(),s.stopPropagation()))}return c.postDispatch&&c.postDispatch.call(this,s),s.result}},handlers:function(e,t){var n,r,i,o,a,s=[],u=t.delegateCount,l=e.target;if(u&&l.nodeType&&!("click"===e.type&&1<=e.button))for(;l!==this;l=l.parentNode||this)if(1===l.nodeType&&("click"!==e.type||!0!==l.disabled)){for(o=[],a={},n=0;n<u;n++)void 0===a[i=(r=t[n]).selector+" "]&&(a[i]=r.needsContext?-1<k(i,this).index(l):k.find(i,this,null,[l]).length),a[i]&&o.push(r);o.length&&s.push({elem:l,handlers:o})}return l=this,u<t.length&&s.push({elem:l,handlers:t.slice(u)}),s},addProp:function(t,e){Object.defineProperty(k.Event.prototype,t,{enumerable:!0,configurable:!0,get:m(e)?function(){if(this.originalEvent)return e(this.originalEvent)}:function(){if(this.originalEvent)return this.originalEvent[t]},set:function(e){Object.defineProperty(this,t,{enumerable:!0,configurable:!0,writable:!0,value:e})}})},fix:function(e){return e[k.expando]?e:new k.Event(e)},special:{load:{noBubble:!0},click:{setup:function(e){var t=this||e;return pe.test(t.type)&&t.click&&A(t,"input")&&De(t,"click",ke),!1},trigger:function(e){var t=this||e;return pe.test(t.type)&&t.click&&A(t,"input")&&De(t,"click"),!0},_default:function(e){var t=e.target;return pe.test(t.type)&&t.click&&A(t,"input")&&Q.get(t,"click")||A(t,"a")}},beforeunload:{postDispatch:function(e){void 0!==e.result&&e.originalEvent&&(e.originalEvent.returnValue=e.result)}}}},k.removeEvent=function(e,t,n){e.removeEventListener&&e.removeEventListener(t,n)},k.Event=function(e,t){if(!(this instanceof k.Event))return new k.Event(e,t);e&&e.type?(this.originalEvent=e,this.type=e.type,this.isDefaultPrevented=e.defaultPrevented||void 0===e.defaultPrevented&&!1===e.returnValue?ke:Se,this.target=e.target&&3===e.target.nodeType?e.target.parentNode:e.target,this.currentTarget=e.currentTarget,this.relatedTarget=e.relatedTarget):this.type=e,t&&k.extend(this,t),this.timeStamp=e&&e.timeStamp||Date.now(),this[k.expando]=!0},k.Event.prototype={constructor:k.Event,isDefaultPrevented:Se,isPropagationStopped:Se,isImmediatePropagationStopped:Se,isSimulated:!1,preventDefault:function(){var e=this.originalEvent;this.isDefaultPrevented=ke,e&&!this.isSimulated&&e.preventDefault()},stopPropagation:function(){var e=this.originalEvent;this.isPropagationStopped=ke,e&&!this.isSimulated&&e.stopPropagation()},stopImmediatePropagation:function(){var e=this.originalEvent;this.isImmediatePropagationStopped=ke,e&&!this.isSimulated&&e.stopImmediatePropagation(),this.stopPropagation()}},k.each({altKey:!0,bubbles:!0,cancelable:!0,changedTouches:!0,ctrlKey:!0,detail:!0,eventPhase:!0,metaKey:!0,pageX:!0,pageY:!0,shiftKey:!0,view:!0,"char":!0,code:!0,charCode:!0,key:!0,keyCode:!0,button:!0,buttons:!0,clientX:!0,clientY:!0,offsetX:!0,offsetY:!0,pointerId:!0,pointerType:!0,screenX:!0,screenY:!0,targetTouches:!0,toElement:!0,touches:!0,which:function(e){var t=e.button;return null==e.which&&Te.test(e.type)?null!=e.charCode?e.charCode:e.keyCode:!e.which&&void 0!==t&&Ce.test(e.type)?1&t?1:2&t?3:4&t?2:0:e.which}},k.event.addProp),k.each({focus:"focusin",blur:"focusout"},function(e,t){k.event.special[e]={setup:function(){return De(this,e,Ne),!1},trigger:function(){return De(this,e),!0},delegateType:t}}),k.each({mouseenter:"mouseover",mouseleave:"mouseout",pointerenter:"pointerover",pointerleave:"pointerout"},function(e,i){k.event.special[e]={delegateType:i,bindType:i,handle:function(e){var t,n=e.relatedTarget,r=e.handleObj;return n&&(n===this||k.contains(this,n))||(e.type=r.origType,t=r.handler.apply(this,arguments),e.type=i),t}}}),k.fn.extend({on:function(e,t,n,r){return Ae(this,e,t,n,r)},one:function(e,t,n,r){return Ae(this,e,t,n,r,1)},off:function(e,t,n){var r,i;if(e&&e.preventDefault&&e.handleObj)return r=e.handleObj,k(e.delegateTarget).off(r.namespace?r.origType+"."+r.namespace:r.origType,r.selector,r.handler),this;if("object"==typeof e){for(i in e)this.off(i,t,e[i]);return this}return!1!==t&&"function"!=typeof t||(n=t,t=void 0),!1===n&&(n=Se),this.each(function(){k.event.remove(this,e,n,t)})}});var je=/<(?!area|br|col|embed|hr|img|input|link|meta|param)(([a-z][^\/\0>\x20\t\r\n\f]*)[^>]*)\/>/gi,qe=/<script|<style|<link/i,Le=/checked\s*(?:[^=]|=\s*.checked.)/i,He=/^\s*<!(?:\[CDATA\[|--)|(?:\]\]|--)>\s*$/g;function Oe(e,t){return A(e,"table")&&A(11!==t.nodeType?t:t.firstChild,"tr")&&k(e).children("tbody")[0]||e}function Pe(e){return e.type=(null!==e.getAttribute("type"))+"/"+e.type,e}function Re(e){return"true/"===(e.type||"").slice(0,5)?e.type=e.type.slice(5):e.removeAttribute("type"),e}function Me(e,t){var n,r,i,o,a,s,u,l;if(1===t.nodeType){if(Q.hasData(e)&&(o=Q.access(e),a=Q.set(t,o),l=o.events))for(i in delete a.handle,a.events={},l)for(n=0,r=l[i].length;n<r;n++)k.event.add(t,i,l[i][n]);J.hasData(e)&&(s=J.access(e),u=k.extend({},s),J.set(t,u))}}function Ie(n,r,i,o){r=g.apply([],r);var e,t,a,s,u,l,c=0,f=n.length,p=f-1,d=r[0],h=m(d);if(h||1<f&&"string"==typeof d&&!y.checkClone&&Le.test(d))return n.each(function(e){var t=n.eq(e);h&&(r[0]=d.call(this,e,t.html())),Ie(t,r,i,o)});if(f&&(t=(e=we(r,n[0].ownerDocument,!1,n,o)).firstChild,1===e.childNodes.length&&(e=t),t||o)){for(s=(a=k.map(ve(e,"script"),Pe)).length;c<f;c++)u=e,c!==p&&(u=k.clone(u,!0,!0),s&&k.merge(a,ve(u,"script"))),i.call(n[c],u,c);if(s)for(l=a[a.length-1].ownerDocument,k.map(a,Re),c=0;c<s;c++)u=a[c],he.test(u.type||"")&&!Q.access(u,"globalEval")&&k.contains(l,u)&&(u.src&&"module"!==(u.type||"").toLowerCase()?k._evalUrl&&!u.noModule&&k._evalUrl(u.src,{nonce:u.nonce||u.getAttribute("nonce")}):b(u.textContent.replace(He,""),u,l))}return n}function We(e,t,n){for(var r,i=t?k.filter(t,e):e,o=0;null!=(r=i[o]);o++)n||1!==r.nodeType||k.cleanData(ve(r)),r.parentNode&&(n&&oe(r)&&ye(ve(r,"script")),r.parentNode.removeChild(r));return e}k.extend({htmlPrefilter:function(e){return e.replace(je,"<$1></$2>")},clone:function(e,t,n){var r,i,o,a,s,u,l,c=e.cloneNode(!0),f=oe(e);if(!(y.noCloneChecked||1!==e.nodeType&&11!==e.nodeType||k.isXMLDoc(e)))for(a=ve(c),r=0,i=(o=ve(e)).length;r<i;r++)s=o[r],u=a[r],void 0,"input"===(l=u.nodeName.toLowerCase())&&pe.test(s.type)?u.checked=s.checked:"input"!==l&&"textarea"!==l||(u.defaultValue=s.defaultValue);if(t)if(n)for(o=o||ve(e),a=a||ve(c),r=0,i=o.length;r<i;r++)Me(o[r],a[r]);else Me(e,c);return 0<(a=ve(c,"script")).length&&ye(a,!f&&ve(e,"script")),c},cleanData:function(e){for(var t,n,r,i=k.event.special,o=0;void 0!==(n=e[o]);o++)if(G(n)){if(t=n[Q.expando]){if(t.events)for(r in t.events)i[r]?k.event.remove(n,r):k.removeEvent(n,r,t.handle);n[Q.expando]=void 0}n[J.expando]&&(n[J.expando]=void 0)}}}),k.fn.extend({detach:function(e){return We(this,e,!0)},remove:function(e){return We(this,e)},text:function(e){return _(this,function(e){return void 0===e?k.text(this):this.empty().each(function(){1!==this.nodeType&&11!==this.nodeType&&9!==this.nodeType||(this.textContent=e)})},null,e,arguments.length)},append:function(){return Ie(this,arguments,function(e){1!==this.nodeType&&11!==this.nodeType&&9!==this.nodeType||Oe(this,e).appendChild(e)})},prepend:function(){return Ie(this,arguments,function(e){if(1===this.nodeType||11===this.nodeType||9===this.nodeType){var t=Oe(this,e);t.insertBefore(e,t.firstChild)}})},before:function(){return Ie(this,arguments,function(e){this.parentNode&&this.parentNode.insertBefore(e,this)})},after:function(){return Ie(this,arguments,function(e){this.parentNode&&this.parentNode.insertBefore(e,this.nextSibling)})},empty:function(){for(var e,t=0;null!=(e=this[t]);t++)1===e.nodeType&&(k.cleanData(ve(e,!1)),e.textContent="");return this},clone:function(e,t){return e=null!=e&&e,t=null==t?e:t,this.map(function(){return k.clone(this,e,t)})},html:function(e){return _(this,function(e){var t=this[0]||{},n=0,r=this.length;if(void 0===e&&1===t.nodeType)return t.innerHTML;if("string"==typeof e&&!qe.test(e)&&!ge[(de.exec(e)||["",""])[1].toLowerCase()]){e=k.htmlPrefilter(e);try{for(;n<r;n++)1===(t=this[n]||{}).nodeType&&(k.cleanData(ve(t,!1)),t.innerHTML=e);t=0}catch(e){}}t&&this.empty().append(e)},null,e,arguments.length)},replaceWith:function(){var n=[];return Ie(this,arguments,function(e){var t=this.parentNode;k.inArray(this,n)<0&&(k.cleanData(ve(this)),t&&t.replaceChild(e,this))},n)}}),k.each({appendTo:"append",prependTo:"prepend",insertBefore:"before",insertAfter:"after",replaceAll:"replaceWith"},function(e,a){k.fn[e]=function(e){for(var t,n=[],r=k(e),i=r.length-1,o=0;o<=i;o++)t=o===i?this:this.clone(!0),k(r[o])[a](t),u.apply(n,t.get());return this.pushStack(n)}});var $e=new RegExp("^("+te+")(?!px)[a-z%]+$","i"),Fe=function(e){var t=e.ownerDocument.defaultView;return t&&t.opener||(t=C),t.getComputedStyle(e)},Be=new RegExp(re.join("|"),"i");function _e(e,t,n){var r,i,o,a,s=e.style;return(n=n||Fe(e))&&(""!==(a=n.getPropertyValue(t)||n[t])||oe(e)||(a=k.style(e,t)),!y.pixelBoxStyles()&&$e.test(a)&&Be.test(t)&&(r=s.width,i=s.minWidth,o=s.maxWidth,s.minWidth=s.maxWidth=s.width=a,a=n.width,s.width=r,s.minWidth=i,s.maxWidth=o)),void 0!==a?a+"":a}function ze(e,t){return{get:function(){if(!e())return(this.get=t).apply(this,arguments);delete this.get}}}!function(){function e(){if(u){s.style.cssText="position:absolute;left:-11111px;width:60px;margin-top:1px;padding:0;border:0",u.style.cssText="position:relative;display:block;box-sizing:border-box;overflow:scroll;margin:auto;border:1px;padding:1px;width:60%;top:1%",ie.appendChild(s).appendChild(u);var e=C.getComputedStyle(u);n="1%"!==e.top,a=12===t(e.marginLeft),u.style.right="60%",o=36===t(e.right),r=36===t(e.width),u.style.position="absolute",i=12===t(u.offsetWidth/3),ie.removeChild(s),u=null}}function t(e){return Math.round(parseFloat(e))}var n,r,i,o,a,s=E.createElement("div"),u=E.createElement("div");u.style&&(u.style.backgroundClip="content-box",u.cloneNode(!0).style.backgroundClip="",y.clearCloneStyle="content-box"===u.style.backgroundClip,k.extend(y,{boxSizingReliable:function(){return e(),r},pixelBoxStyles:function(){return e(),o},pixelPosition:function(){return e(),n},reliableMarginLeft:function(){return e(),a},scrollboxSize:function(){return e(),i}}))}();var Ue=["Webkit","Moz","ms"],Xe=E.createElement("div").style,Ve={};function Ge(e){var t=k.cssProps[e]||Ve[e];return t||(e in Xe?e:Ve[e]=function(e){var t=e[0].toUpperCase()+e.slice(1),n=Ue.length;while(n--)if((e=Ue[n]+t)in Xe)return e}(e)||e)}var Ye=/^(none|table(?!-c[ea]).+)/,Qe=/^--/,Je={position:"absolute",visibility:"hidden",display:"block"},Ke={letterSpacing:"0",fontWeight:"400"};function Ze(e,t,n){var r=ne.exec(t);return r?Math.max(0,r[2]-(n||0))+(r[3]||"px"):t}function et(e,t,n,r,i,o){var a="width"===t?1:0,s=0,u=0;if(n===(r?"border":"content"))return 0;for(;a<4;a+=2)"margin"===n&&(u+=k.css(e,n+re[a],!0,i)),r?("content"===n&&(u-=k.css(e,"padding"+re[a],!0,i)),"margin"!==n&&(u-=k.css(e,"border"+re[a]+"Width",!0,i))):(u+=k.css(e,"padding"+re[a],!0,i),"padding"!==n?u+=k.css(e,"border"+re[a]+"Width",!0,i):s+=k.css(e,"border"+re[a]+"Width",!0,i));return!r&&0<=o&&(u+=Math.max(0,Math.ceil(e["offset"+t[0].toUpperCase()+t.slice(1)]-o-u-s-.5))||0),u}function tt(e,t,n){var r=Fe(e),i=(!y.boxSizingReliable()||n)&&"border-box"===k.css(e,"boxSizing",!1,r),o=i,a=_e(e,t,r),s="offset"+t[0].toUpperCase()+t.slice(1);if($e.test(a)){if(!n)return a;a="auto"}return(!y.boxSizingReliable()&&i||"auto"===a||!parseFloat(a)&&"inline"===k.css(e,"display",!1,r))&&e.getClientRects().length&&(i="border-box"===k.css(e,"boxSizing",!1,r),(o=s in e)&&(a=e[s])),(a=parseFloat(a)||0)+et(e,t,n||(i?"border":"content"),o,r,a)+"px"}function nt(e,t,n,r,i){return new nt.prototype.init(e,t,n,r,i)}k.extend({cssHooks:{opacity:{get:function(e,t){if(t){var n=_e(e,"opacity");return""===n?"1":n}}}},cssNumber:{animationIterationCount:!0,columnCount:!0,fillOpacity:!0,flexGrow:!0,flexShrink:!0,fontWeight:!0,gridArea:!0,gridColumn:!0,gridColumnEnd:!0,gridColumnStart:!0,gridRow:!0,gridRowEnd:!0,gridRowStart:!0,lineHeight:!0,opacity:!0,order:!0,orphans:!0,widows:!0,zIndex:!0,zoom:!0},cssProps:{},style:function(e,t,n,r){if(e&&3!==e.nodeType&&8!==e.nodeType&&e.style){var i,o,a,s=V(t),u=Qe.test(t),l=e.style;if(u||(t=Ge(s)),a=k.cssHooks[t]||k.cssHooks[s],void 0===n)return a&&"get"in a&&void 0!==(i=a.get(e,!1,r))?i:l[t];"string"===(o=typeof n)&&(i=ne.exec(n))&&i[1]&&(n=le(e,t,i),o="number"),null!=n&&n==n&&("number"!==o||u||(n+=i&&i[3]||(k.cssNumber[s]?"":"px")),y.clearCloneStyle||""!==n||0!==t.indexOf("background")||(l[t]="inherit"),a&&"set"in a&&void 0===(n=a.set(e,n,r))||(u?l.setProperty(t,n):l[t]=n))}},css:function(e,t,n,r){var i,o,a,s=V(t);return Qe.test(t)||(t=Ge(s)),(a=k.cssHooks[t]||k.cssHooks[s])&&"get"in a&&(i=a.get(e,!0,n)),void 0===i&&(i=_e(e,t,r)),"normal"===i&&t in Ke&&(i=Ke[t]),""===n||n?(o=parseFloat(i),!0===n||isFinite(o)?o||0:i):i}}),k.each(["height","width"],function(e,u){k.cssHooks[u]={get:function(e,t,n){if(t)return!Ye.test(k.css(e,"display"))||e.getClientRects().length&&e.getBoundingClientRect().width?tt(e,u,n):ue(e,Je,function(){return tt(e,u,n)})},set:function(e,t,n){var r,i=Fe(e),o=!y.scrollboxSize()&&"absolute"===i.position,a=(o||n)&&"border-box"===k.css(e,"boxSizing",!1,i),s=n?et(e,u,n,a,i):0;return a&&o&&(s-=Math.ceil(e["offset"+u[0].toUpperCase()+u.slice(1)]-parseFloat(i[u])-et(e,u,"border",!1,i)-.5)),s&&(r=ne.exec(t))&&"px"!==(r[3]||"px")&&(e.style[u]=t,t=k.css(e,u)),Ze(0,t,s)}}}),k.cssHooks.marginLeft=ze(y.reliableMarginLeft,function(e,t){if(t)return(parseFloat(_e(e,"marginLeft"))||e.getBoundingClientRect().left-ue(e,{marginLeft:0},function(){return e.getBoundingClientRect().left}))+"px"}),k.each({margin:"",padding:"",border:"Width"},function(i,o){k.cssHooks[i+o]={expand:function(e){for(var t=0,n={},r="string"==typeof e?e.split(" "):[e];t<4;t++)n[i+re[t]+o]=r[t]||r[t-2]||r[0];return n}},"margin"!==i&&(k.cssHooks[i+o].set=Ze)}),k.fn.extend({css:function(e,t){return _(this,function(e,t,n){var r,i,o={},a=0;if(Array.isArray(t)){for(r=Fe(e),i=t.length;a<i;a++)o[t[a]]=k.css(e,t[a],!1,r);return o}return void 0!==n?k.style(e,t,n):k.css(e,t)},e,t,1<arguments.length)}}),((k.Tween=nt).prototype={constructor:nt,init:function(e,t,n,r,i,o){this.elem=e,this.prop=n,this.easing=i||k.easing._default,this.options=t,this.start=this.now=this.cur(),this.end=r,this.unit=o||(k.cssNumber[n]?"":"px")},cur:function(){var e=nt.propHooks[this.prop];return e&&e.get?e.get(this):nt.propHooks._default.get(this)},run:function(e){var t,n=nt.propHooks[this.prop];return this.options.duration?this.pos=t=k.easing[this.easing](e,this.options.duration*e,0,1,this.options.duration):this.pos=t=e,this.now=(this.end-this.start)*t+this.start,this.options.step&&this.options.step.call(this.elem,this.now,this),n&&n.set?n.set(this):nt.propHooks._default.set(this),this}}).init.prototype=nt.prototype,(nt.propHooks={_default:{get:function(e){var t;return 1!==e.elem.nodeType||null!=e.elem[e.prop]&&null==e.elem.style[e.prop]?e.elem[e.prop]:(t=k.css(e.elem,e.prop,""))&&"auto"!==t?t:0},set:function(e){k.fx.step[e.prop]?k.fx.step[e.prop](e):1!==e.elem.nodeType||!k.cssHooks[e.prop]&&null==e.elem.style[Ge(e.prop)]?e.elem[e.prop]=e.now:k.style(e.elem,e.prop,e.now+e.unit)}}}).scrollTop=nt.propHooks.scrollLeft={set:function(e){e.elem.nodeType&&e.elem.parentNode&&(e.elem[e.prop]=e.now)}},k.easing={linear:function(e){return e},swing:function(e){return.5-Math.cos(e*Math.PI)/2},_default:"swing"},k.fx=nt.prototype.init,k.fx.step={};var rt,it,ot,at,st=/^(?:toggle|show|hide)$/,ut=/queueHooks$/;function lt(){it&&(!1===E.hidden&&C.requestAnimationFrame?C.requestAnimationFrame(lt):C.setTimeout(lt,k.fx.interval),k.fx.tick())}function ct(){return C.setTimeout(function(){rt=void 0}),rt=Date.now()}function ft(e,t){var n,r=0,i={height:e};for(t=t?1:0;r<4;r+=2-t)i["margin"+(n=re[r])]=i["padding"+n]=e;return t&&(i.opacity=i.width=e),i}function pt(e,t,n){for(var r,i=(dt.tweeners[t]||[]).concat(dt.tweeners["*"]),o=0,a=i.length;o<a;o++)if(r=i[o].call(n,t,e))return r}function dt(o,e,t){var n,a,r=0,i=dt.prefilters.length,s=k.Deferred().always(function(){delete u.elem}),u=function(){if(a)return!1;for(var e=rt||ct(),t=Math.max(0,l.startTime+l.duration-e),n=1-(t/l.duration||0),r=0,i=l.tweens.length;r<i;r++)l.tweens[r].run(n);return s.notifyWith(o,[l,n,t]),n<1&&i?t:(i||s.notifyWith(o,[l,1,0]),s.resolveWith(o,[l]),!1)},l=s.promise({elem:o,props:k.extend({},e),opts:k.extend(!0,{specialEasing:{},easing:k.easing._default},t),originalProperties:e,originalOptions:t,startTime:rt||ct(),duration:t.duration,tweens:[],createTween:function(e,t){var n=k.Tween(o,l.opts,e,t,l.opts.specialEasing[e]||l.opts.easing);return l.tweens.push(n),n},stop:function(e){var t=0,n=e?l.tweens.length:0;if(a)return this;for(a=!0;t<n;t++)l.tweens[t].run(1);return e?(s.notifyWith(o,[l,1,0]),s.resolveWith(o,[l,e])):s.rejectWith(o,[l,e]),this}}),c=l.props;for(!function(e,t){var n,r,i,o,a;for(n in e)if(i=t[r=V(n)],o=e[n],Array.isArray(o)&&(i=o[1],o=e[n]=o[0]),n!==r&&(e[r]=o,delete e[n]),(a=k.cssHooks[r])&&"expand"in a)for(n in o=a.expand(o),delete e[r],o)n in e||(e[n]=o[n],t[n]=i);else t[r]=i}(c,l.opts.specialEasing);r<i;r++)if(n=dt.prefilters[r].call(l,o,c,l.opts))return m(n.stop)&&(k._queueHooks(l.elem,l.opts.queue).stop=n.stop.bind(n)),n;return k.map(c,pt,l),m(l.opts.start)&&l.opts.start.call(o,l),l.progress(l.opts.progress).done(l.opts.done,l.opts.complete).fail(l.opts.fail).always(l.opts.always),k.fx.timer(k.extend(u,{elem:o,anim:l,queue:l.opts.queue})),l}k.Animation=k.extend(dt,{tweeners:{"*":[function(e,t){var n=this.createTween(e,t);return le(n.elem,e,ne.exec(t),n),n}]},tweener:function(e,t){m(e)?(t=e,e=["*"]):e=e.match(R);for(var n,r=0,i=e.length;r<i;r++)n=e[r],dt.tweeners[n]=dt.tweeners[n]||[],dt.tweeners[n].unshift(t)},prefilters:[function(e,t,n){var r,i,o,a,s,u,l,c,f="width"in t||"height"in t,p=this,d={},h=e.style,g=e.nodeType&&se(e),v=Q.get(e,"fxshow");for(r in n.queue||(null==(a=k._queueHooks(e,"fx")).unqueued&&(a.unqueued=0,s=a.empty.fire,a.empty.fire=function(){a.unqueued||s()}),a.unqueued++,p.always(function(){p.always(function(){a.unqueued--,k.queue(e,"fx").length||a.empty.fire()})})),t)if(i=t[r],st.test(i)){if(delete t[r],o=o||"toggle"===i,i===(g?"hide":"show")){if("show"!==i||!v||void 0===v[r])continue;g=!0}d[r]=v&&v[r]||k.style(e,r)}if((u=!k.isEmptyObject(t))||!k.isEmptyObject(d))for(r in f&&1===e.nodeType&&(n.overflow=[h.overflow,h.overflowX,h.overflowY],null==(l=v&&v.display)&&(l=Q.get(e,"display")),"none"===(c=k.css(e,"display"))&&(l?c=l:(fe([e],!0),l=e.style.display||l,c=k.css(e,"display"),fe([e]))),("inline"===c||"inline-block"===c&&null!=l)&&"none"===k.css(e,"float")&&(u||(p.done(function(){h.display=l}),null==l&&(c=h.display,l="none"===c?"":c)),h.display="inline-block")),n.overflow&&(h.overflow="hidden",p.always(function(){h.overflow=n.overflow[0],h.overflowX=n.overflow[1],h.overflowY=n.overflow[2]})),u=!1,d)u||(v?"hidden"in v&&(g=v.hidden):v=Q.access(e,"fxshow",{display:l}),o&&(v.hidden=!g),g&&fe([e],!0),p.done(function(){for(r in g||fe([e]),Q.remove(e,"fxshow"),d)k.style(e,r,d[r])})),u=pt(g?v[r]:0,r,p),r in v||(v[r]=u.start,g&&(u.end=u.start,u.start=0))}],prefilter:function(e,t){t?dt.prefilters.unshift(e):dt.prefilters.push(e)}}),k.speed=function(e,t,n){var r=e&&"object"==typeof e?k.extend({},e):{complete:n||!n&&t||m(e)&&e,duration:e,easing:n&&t||t&&!m(t)&&t};return k.fx.off?r.duration=0:"number"!=typeof r.duration&&(r.duration in k.fx.speeds?r.duration=k.fx.speeds[r.duration]:r.duration=k.fx.speeds._default),null!=r.queue&&!0!==r.queue||(r.queue="fx"),r.old=r.complete,r.complete=function(){m(r.old)&&r.old.call(this),r.queue&&k.dequeue(this,r.queue)},r},k.fn.extend({fadeTo:function(e,t,n,r){return this.filter(se).css("opacity",0).show().end().animate({opacity:t},e,n,r)},animate:function(t,e,n,r){var i=k.isEmptyObject(t),o=k.speed(e,n,r),a=function(){var e=dt(this,k.extend({},t),o);(i||Q.get(this,"finish"))&&e.stop(!0)};return a.finish=a,i||!1===o.queue?this.each(a):this.queue(o.queue,a)},stop:function(i,e,o){var a=function(e){var t=e.stop;delete e.stop,t(o)};return"string"!=typeof i&&(o=e,e=i,i=void 0),e&&!1!==i&&this.queue(i||"fx",[]),this.each(function(){var e=!0,t=null!=i&&i+"queueHooks",n=k.timers,r=Q.get(this);if(t)r[t]&&r[t].stop&&a(r[t]);else for(t in r)r[t]&&r[t].stop&&ut.test(t)&&a(r[t]);for(t=n.length;t--;)n[t].elem!==this||null!=i&&n[t].queue!==i||(n[t].anim.stop(o),e=!1,n.splice(t,1));!e&&o||k.dequeue(this,i)})},finish:function(a){return!1!==a&&(a=a||"fx"),this.each(function(){var e,t=Q.get(this),n=t[a+"queue"],r=t[a+"queueHooks"],i=k.timers,o=n?n.length:0;for(t.finish=!0,k.queue(this,a,[]),r&&r.stop&&r.stop.call(this,!0),e=i.length;e--;)i[e].elem===this&&i[e].queue===a&&(i[e].anim.stop(!0),i.splice(e,1));for(e=0;e<o;e++)n[e]&&n[e].finish&&n[e].finish.call(this);delete t.finish})}}),k.each(["toggle","show","hide"],function(e,r){var i=k.fn[r];k.fn[r]=function(e,t,n){return null==e||"boolean"==typeof e?i.apply(this,arguments):this.animate(ft(r,!0),e,t,n)}}),k.each({slideDown:ft("show"),slideUp:ft("hide"),slideToggle:ft("toggle"),fadeIn:{opacity:"show"},fadeOut:{opacity:"hide"},fadeToggle:{opacity:"toggle"}},function(e,r){k.fn[e]=function(e,t,n){return this.animate(r,e,t,n)}}),k.timers=[],k.fx.tick=function(){var e,t=0,n=k.timers;for(rt=Date.now();t<n.length;t++)(e=n[t])()||n[t]!==e||n.splice(t--,1);n.length||k.fx.stop(),rt=void 0},k.fx.timer=function(e){k.timers.push(e),k.fx.start()},k.fx.interval=13,k.fx.start=function(){it||(it=!0,lt())},k.fx.stop=function(){it=null},k.fx.speeds={slow:600,fast:200,_default:400},k.fn.delay=function(r,e){return r=k.fx&&k.fx.speeds[r]||r,e=e||"fx",this.queue(e,function(e,t){var n=C.setTimeout(e,r);t.stop=function(){C.clearTimeout(n)}})},ot=E.createElement("input"),at=E.createElement("select").appendChild(E.createElement("option")),ot.type="checkbox",y.checkOn=""!==ot.value,y.optSelected=at.selected,(ot=E.createElement("input")).value="t",ot.type="radio",y.radioValue="t"===ot.value;var ht,gt=k.expr.attrHandle;k.fn.extend({attr:function(e,t){return _(this,k.attr,e,t,1<arguments.length)},removeAttr:function(e){return this.each(function(){k.removeAttr(this,e)})}}),k.extend({attr:function(e,t,n){var r,i,o=e.nodeType;if(3!==o&&8!==o&&2!==o)return"undefined"==typeof e.getAttribute?k.prop(e,t,n):(1===o&&k.isXMLDoc(e)||(i=k.attrHooks[t.toLowerCase()]||(k.expr.match.bool.test(t)?ht:void 0)),void 0!==n?null===n?void k.removeAttr(e,t):i&&"set"in i&&void 0!==(r=i.set(e,n,t))?r:(e.setAttribute(t,n+""),n):i&&"get"in i&&null!==(r=i.get(e,t))?r:null==(r=k.find.attr(e,t))?void 0:r)},attrHooks:{type:{set:function(e,t){if(!y.radioValue&&"radio"===t&&A(e,"input")){var n=e.value;return e.setAttribute("type",t),n&&(e.value=n),t}}}},removeAttr:function(e,t){var n,r=0,i=t&&t.match(R);if(i&&1===e.nodeType)while(n=i[r++])e.removeAttribute(n)}}),ht={set:function(e,t,n){return!1===t?k.removeAttr(e,n):e.setAttribute(n,n),n}},k.each(k.expr.match.bool.source.match(/\w+/g),function(e,t){var a=gt[t]||k.find.attr;gt[t]=function(e,t,n){var r,i,o=t.toLowerCase();return n||(i=gt[o],gt[o]=r,r=null!=a(e,t,n)?o:null,gt[o]=i),r}});var vt=/^(?:input|select|textarea|button)$/i,yt=/^(?:a|area)$/i;function mt(e){return(e.match(R)||[]).join(" ")}function xt(e){return e.getAttribute&&e.getAttribute("class")||""}function bt(e){return Array.isArray(e)?e:"string"==typeof e&&e.match(R)||[]}k.fn.extend({prop:function(e,t){return _(this,k.prop,e,t,1<arguments.length)},removeProp:function(e){return this.each(function(){delete this[k.propFix[e]||e]})}}),k.extend({prop:function(e,t,n){var r,i,o=e.nodeType;if(3!==o&&8!==o&&2!==o)return 1===o&&k.isXMLDoc(e)||(t=k.propFix[t]||t,i=k.propHooks[t]),void 0!==n?i&&"set"in i&&void 0!==(r=i.set(e,n,t))?r:e[t]=n:i&&"get"in i&&null!==(r=i.get(e,t))?r:e[t]},propHooks:{tabIndex:{get:function(e){var t=k.find.attr(e,"tabindex");return t?parseInt(t,10):vt.test(e.nodeName)||yt.test(e.nodeName)&&e.href?0:-1}}},propFix:{"for":"htmlFor","class":"className"}}),y.optSelected||(k.propHooks.selected={get:function(e){var t=e.parentNode;return t&&t.parentNode&&t.parentNode.selectedIndex,null},set:function(e){var t=e.parentNode;t&&(t.selectedIndex,t.parentNode&&t.parentNode.selectedIndex)}}),k.each(["tabIndex","readOnly","maxLength","cellSpacing","cellPadding","rowSpan","colSpan","useMap","frameBorder","contentEditable"],function(){k.propFix[this.toLowerCase()]=this}),k.fn.extend({addClass:function(t){var e,n,r,i,o,a,s,u=0;if(m(t))return this.each(function(e){k(this).addClass(t.call(this,e,xt(this)))});if((e=bt(t)).length)while(n=this[u++])if(i=xt(n),r=1===n.nodeType&&" "+mt(i)+" "){a=0;while(o=e[a++])r.indexOf(" "+o+" ")<0&&(r+=o+" ");i!==(s=mt(r))&&n.setAttribute("class",s)}return this},removeClass:function(t){var e,n,r,i,o,a,s,u=0;if(m(t))return this.each(function(e){k(this).removeClass(t.call(this,e,xt(this)))});if(!arguments.length)return this.attr("class","");if((e=bt(t)).length)while(n=this[u++])if(i=xt(n),r=1===n.nodeType&&" "+mt(i)+" "){a=0;while(o=e[a++])while(-1<r.indexOf(" "+o+" "))r=r.replace(" "+o+" "," ");i!==(s=mt(r))&&n.setAttribute("class",s)}return this},toggleClass:function(i,t){var o=typeof i,a="string"===o||Array.isArray(i);return"boolean"==typeof t&&a?t?this.addClass(i):this.removeClass(i):m(i)?this.each(function(e){k(this).toggleClass(i.call(this,e,xt(this),t),t)}):this.each(function(){var e,t,n,r;if(a){t=0,n=k(this),r=bt(i);while(e=r[t++])n.hasClass(e)?n.removeClass(e):n.addClass(e)}else void 0!==i&&"boolean"!==o||((e=xt(this))&&Q.set(this,"__className__",e),this.setAttribute&&this.setAttribute("class",e||!1===i?"":Q.get(this,"__className__")||""))})},hasClass:function(e){var t,n,r=0;t=" "+e+" ";while(n=this[r++])if(1===n.nodeType&&-1<(" "+mt(xt(n))+" ").indexOf(t))return!0;return!1}});var wt=/\r/g;k.fn.extend({val:function(n){var r,e,i,t=this[0];return arguments.length?(i=m(n),this.each(function(e){var t;1===this.nodeType&&(null==(t=i?n.call(this,e,k(this).val()):n)?t="":"number"==typeof t?t+="":Array.isArray(t)&&(t=k.map(t,function(e){return null==e?"":e+""})),(r=k.valHooks[this.type]||k.valHooks[this.nodeName.toLowerCase()])&&"set"in r&&void 0!==r.set(this,t,"value")||(this.value=t))})):t?(r=k.valHooks[t.type]||k.valHooks[t.nodeName.toLowerCase()])&&"get"in r&&void 0!==(e=r.get(t,"value"))?e:"string"==typeof(e=t.value)?e.replace(wt,""):null==e?"":e:void 0}}),k.extend({valHooks:{option:{get:function(e){var t=k.find.attr(e,"value");return null!=t?t:mt(k.text(e))}},select:{get:function(e){var t,n,r,i=e.options,o=e.selectedIndex,a="select-one"===e.type,s=a?null:[],u=a?o+1:i.length;for(r=o<0?u:a?o:0;r<u;r++)if(((n=i[r]).selected||r===o)&&!n.disabled&&(!n.parentNode.disabled||!A(n.parentNode,"optgroup"))){if(t=k(n).val(),a)return t;s.push(t)}return s},set:function(e,t){var n,r,i=e.options,o=k.makeArray(t),a=i.length;while(a--)((r=i[a]).selected=-1<k.inArray(k.valHooks.option.get(r),o))&&(n=!0);return n||(e.selectedIndex=-1),o}}}}),k.each(["radio","checkbox"],function(){k.valHooks[this]={set:function(e,t){if(Array.isArray(t))return e.checked=-1<k.inArray(k(e).val(),t)}},y.checkOn||(k.valHooks[this].get=function(e){return null===e.getAttribute("value")?"on":e.value})}),y.focusin="onfocusin"in C;var Tt=/^(?:focusinfocus|focusoutblur)$/,Ct=function(e){e.stopPropagation()};k.extend(k.event,{trigger:function(e,t,n,r){var i,o,a,s,u,l,c,f,p=[n||E],d=v.call(e,"type")?e.type:e,h=v.call(e,"namespace")?e.namespace.split("."):[];if(o=f=a=n=n||E,3!==n.nodeType&&8!==n.nodeType&&!Tt.test(d+k.event.triggered)&&(-1<d.indexOf(".")&&(d=(h=d.split(".")).shift(),h.sort()),u=d.indexOf(":")<0&&"on"+d,(e=e[k.expando]?e:new k.Event(d,"object"==typeof e&&e)).isTrigger=r?2:3,e.namespace=h.join("."),e.rnamespace=e.namespace?new RegExp("(^|\\.)"+h.join("\\.(?:.*\\.|)")+"(\\.|$)"):null,e.result=void 0,e.target||(e.target=n),t=null==t?[e]:k.makeArray(t,[e]),c=k.event.special[d]||{},r||!c.trigger||!1!==c.trigger.apply(n,t))){if(!r&&!c.noBubble&&!x(n)){for(s=c.delegateType||d,Tt.test(s+d)||(o=o.parentNode);o;o=o.parentNode)p.push(o),a=o;a===(n.ownerDocument||E)&&p.push(a.defaultView||a.parentWindow||C)}i=0;while((o=p[i++])&&!e.isPropagationStopped())f=o,e.type=1<i?s:c.bindType||d,(l=(Q.get(o,"events")||{})[e.type]&&Q.get(o,"handle"))&&l.apply(o,t),(l=u&&o[u])&&l.apply&&G(o)&&(e.result=l.apply(o,t),!1===e.result&&e.preventDefault());return e.type=d,r||e.isDefaultPrevented()||c._default&&!1!==c._default.apply(p.pop(),t)||!G(n)||u&&m(n[d])&&!x(n)&&((a=n[u])&&(n[u]=null),k.event.triggered=d,e.isPropagationStopped()&&f.addEventListener(d,Ct),n[d](),e.isPropagationStopped()&&f.removeEventListener(d,Ct),k.event.triggered=void 0,a&&(n[u]=a)),e.result}},simulate:function(e,t,n){var r=k.extend(new k.Event,n,{type:e,isSimulated:!0});k.event.trigger(r,null,t)}}),k.fn.extend({trigger:function(e,t){return this.each(function(){k.event.trigger(e,t,this)})},triggerHandler:function(e,t){var n=this[0];if(n)return k.event.trigger(e,t,n,!0)}}),y.focusin||k.each({focus:"focusin",blur:"focusout"},function(n,r){var i=function(e){k.event.simulate(r,e.target,k.event.fix(e))};k.event.special[r]={setup:function(){var e=this.ownerDocument||this,t=Q.access(e,r);t||e.addEventListener(n,i,!0),Q.access(e,r,(t||0)+1)},teardown:function(){var e=this.ownerDocument||this,t=Q.access(e,r)-1;t?Q.access(e,r,t):(e.removeEventListener(n,i,!0),Q.remove(e,r))}}});var Et=C.location,kt=Date.now(),St=/\?/;k.parseXML=function(e){var t;if(!e||"string"!=typeof e)return null;try{t=(new C.DOMParser).parseFromString(e,"text/xml")}catch(e){t=void 0}return t&&!t.getElementsByTagName("parsererror").length||k.error("Invalid XML: "+e),t};var Nt=/\[\]$/,At=/\r?\n/g,Dt=/^(?:submit|button|image|reset|file)$/i,jt=/^(?:input|select|textarea|keygen)/i;function qt(n,e,r,i){var t;if(Array.isArray(e))k.each(e,function(e,t){r||Nt.test(n)?i(n,t):qt(n+"["+("object"==typeof t&&null!=t?e:"")+"]",t,r,i)});else if(r||"object"!==w(e))i(n,e);else for(t in e)qt(n+"["+t+"]",e[t],r,i)}k.param=function(e,t){var n,r=[],i=function(e,t){var n=m(t)?t():t;r[r.length]=encodeURIComponent(e)+"="+encodeURIComponent(null==n?"":n)};if(null==e)return"";if(Array.isArray(e)||e.jquery&&!k.isPlainObject(e))k.each(e,function(){i(this.name,this.value)});else for(n in e)qt(n,e[n],t,i);return r.join("&")},k.fn.extend({serialize:function(){return k.param(this.serializeArray())},serializeArray:function(){return this.map(function(){var e=k.prop(this,"elements");return e?k.makeArray(e):this}).filter(function(){var e=this.type;return this.name&&!k(this).is(":disabled")&&jt.test(this.nodeName)&&!Dt.test(e)&&(this.checked||!pe.test(e))}).map(function(e,t){var n=k(this).val();return null==n?null:Array.isArray(n)?k.map(n,function(e){return{name:t.name,value:e.replace(At,"\r\n")}}):{name:t.name,value:n.replace(At,"\r\n")}}).get()}});var Lt=/%20/g,Ht=/#.*$/,Ot=/([?&])_=[^&]*/,Pt=/^(.*?):[ \t]*([^\r\n]*)$/gm,Rt=/^(?:GET|HEAD)$/,Mt=/^\/\//,It={},Wt={},$t="*/".concat("*"),Ft=E.createElement("a");function Bt(o){return function(e,t){"string"!=typeof e&&(t=e,e="*");var n,r=0,i=e.toLowerCase().match(R)||[];if(m(t))while(n=i[r++])"+"===n[0]?(n=n.slice(1)||"*",(o[n]=o[n]||[]).unshift(t)):(o[n]=o[n]||[]).push(t)}}function _t(t,i,o,a){var s={},u=t===Wt;function l(e){var r;return s[e]=!0,k.each(t[e]||[],function(e,t){var n=t(i,o,a);return"string"!=typeof n||u||s[n]?u?!(r=n):void 0:(i.dataTypes.unshift(n),l(n),!1)}),r}return l(i.dataTypes[0])||!s["*"]&&l("*")}function zt(e,t){var n,r,i=k.ajaxSettings.flatOptions||{};for(n in t)void 0!==t[n]&&((i[n]?e:r||(r={}))[n]=t[n]);return r&&k.extend(!0,e,r),e}Ft.href=Et.href,k.extend({active:0,lastModified:{},etag:{},ajaxSettings:{url:Et.href,type:"GET",isLocal:/^(?:about|app|app-storage|.+-extension|file|res|widget):$/.test(Et.protocol),global:!0,processData:!0,async:!0,contentType:"application/x-www-form-urlencoded; charset=UTF-8",accepts:{"*":$t,text:"text/plain",html:"text/html",xml:"application/xml, text/xml",json:"application/json, text/javascript"},contents:{xml:/\bxml\b/,html:/\bhtml/,json:/\bjson\b/},responseFields:{xml:"responseXML",text:"responseText",json:"responseJSON"},converters:{"* text":String,"text html":!0,"text json":JSON.parse,"text xml":k.parseXML},flatOptions:{url:!0,context:!0}},ajaxSetup:function(e,t){return t?zt(zt(e,k.ajaxSettings),t):zt(k.ajaxSettings,e)},ajaxPrefilter:Bt(It),ajaxTransport:Bt(Wt),ajax:function(e,t){"object"==typeof e&&(t=e,e=void 0),t=t||{};var c,f,p,n,d,r,h,g,i,o,v=k.ajaxSetup({},t),y=v.context||v,m=v.context&&(y.nodeType||y.jquery)?k(y):k.event,x=k.Deferred(),b=k.Callbacks("once memory"),w=v.statusCode||{},a={},s={},u="canceled",T={readyState:0,getResponseHeader:function(e){var t;if(h){if(!n){n={};while(t=Pt.exec(p))n[t[1].toLowerCase()+" "]=(n[t[1].toLowerCase()+" "]||[]).concat(t[2])}t=n[e.toLowerCase()+" "]}return null==t?null:t.join(", ")},getAllResponseHeaders:function(){return h?p:null},setRequestHeader:function(e,t){return null==h&&(e=s[e.toLowerCase()]=s[e.toLowerCase()]||e,a[e]=t),this},overrideMimeType:function(e){return null==h&&(v.mimeType=e),this},statusCode:function(e){var t;if(e)if(h)T.always(e[T.status]);else for(t in e)w[t]=[w[t],e[t]];return this},abort:function(e){var t=e||u;return c&&c.abort(t),l(0,t),this}};if(x.promise(T),v.url=((e||v.url||Et.href)+"").replace(Mt,Et.protocol+"//"),v.type=t.method||t.type||v.method||v.type,v.dataTypes=(v.dataType||"*").toLowerCase().match(R)||[""],null==v.crossDomain){r=E.createElement("a");try{r.href=v.url,r.href=r.href,v.crossDomain=Ft.protocol+"//"+Ft.host!=r.protocol+"//"+r.host}catch(e){v.crossDomain=!0}}if(v.data&&v.processData&&"string"!=typeof v.data&&(v.data=k.param(v.data,v.traditional)),_t(It,v,t,T),h)return T;for(i in(g=k.event&&v.global)&&0==k.active++&&k.event.trigger("ajaxStart"),v.type=v.type.toUpperCase(),v.hasContent=!Rt.test(v.type),f=v.url.replace(Ht,""),v.hasContent?v.data&&v.processData&&0===(v.contentType||"").indexOf("application/x-www-form-urlencoded")&&(v.data=v.data.replace(Lt,"+")):(o=v.url.slice(f.length),v.data&&(v.processData||"string"==typeof v.data)&&(f+=(St.test(f)?"&":"?")+v.data,delete v.data),!1===v.cache&&(f=f.replace(Ot,"$1"),o=(St.test(f)?"&":"?")+"_="+kt+++o),v.url=f+o),v.ifModified&&(k.lastModified[f]&&T.setRequestHeader("If-Modified-Since",k.lastModified[f]),k.etag[f]&&T.setRequestHeader("If-None-Match",k.etag[f])),(v.data&&v.hasContent&&!1!==v.contentType||t.contentType)&&T.setRequestHeader("Content-Type",v.contentType),T.setRequestHeader("Accept",v.dataTypes[0]&&v.accepts[v.dataTypes[0]]?v.accepts[v.dataTypes[0]]+("*"!==v.dataTypes[0]?", "+$t+"; q=0.01":""):v.accepts["*"]),v.headers)T.setRequestHeader(i,v.headers[i]);if(v.beforeSend&&(!1===v.beforeSend.call(y,T,v)||h))return T.abort();if(u="abort",b.add(v.complete),T.done(v.success),T.fail(v.error),c=_t(Wt,v,t,T)){if(T.readyState=1,g&&m.trigger("ajaxSend",[T,v]),h)return T;v.async&&0<v.timeout&&(d=C.setTimeout(function(){T.abort("timeout")},v.timeout));try{h=!1,c.send(a,l)}catch(e){if(h)throw e;l(-1,e)}}else l(-1,"No Transport");function l(e,t,n,r){var i,o,a,s,u,l=t;h||(h=!0,d&&C.clearTimeout(d),c=void 0,p=r||"",T.readyState=0<e?4:0,i=200<=e&&e<300||304===e,n&&(s=function(e,t,n){var r,i,o,a,s=e.contents,u=e.dataTypes;while("*"===u[0])u.shift(),void 0===r&&(r=e.mimeType||t.getResponseHeader("Content-Type"));if(r)for(i in s)if(s[i]&&s[i].test(r)){u.unshift(i);break}if(u[0]in n)o=u[0];else{for(i in n){if(!u[0]||e.converters[i+" "+u[0]]){o=i;break}a||(a=i)}o=o||a}if(o)return o!==u[0]&&u.unshift(o),n[o]}(v,T,n)),s=function(e,t,n,r){var i,o,a,s,u,l={},c=e.dataTypes.slice();if(c[1])for(a in e.converters)l[a.toLowerCase()]=e.converters[a];o=c.shift();while(o)if(e.responseFields[o]&&(n[e.responseFields[o]]=t),!u&&r&&e.dataFilter&&(t=e.dataFilter(t,e.dataType)),u=o,o=c.shift())if("*"===o)o=u;else if("*"!==u&&u!==o){if(!(a=l[u+" "+o]||l["* "+o]))for(i in l)if((s=i.split(" "))[1]===o&&(a=l[u+" "+s[0]]||l["* "+s[0]])){!0===a?a=l[i]:!0!==l[i]&&(o=s[0],c.unshift(s[1]));break}if(!0!==a)if(a&&e["throws"])t=a(t);else try{t=a(t)}catch(e){return{state:"parsererror",error:a?e:"No conversion from "+u+" to "+o}}}return{state:"success",data:t}}(v,s,T,i),i?(v.ifModified&&((u=T.getResponseHeader("Last-Modified"))&&(k.lastModified[f]=u),(u=T.getResponseHeader("etag"))&&(k.etag[f]=u)),204===e||"HEAD"===v.type?l="nocontent":304===e?l="notmodified":(l=s.state,o=s.data,i=!(a=s.error))):(a=l,!e&&l||(l="error",e<0&&(e=0))),T.status=e,T.statusText=(t||l)+"",i?x.resolveWith(y,[o,l,T]):x.rejectWith(y,[T,l,a]),T.statusCode(w),w=void 0,g&&m.trigger(i?"ajaxSuccess":"ajaxError",[T,v,i?o:a]),b.fireWith(y,[T,l]),g&&(m.trigger("ajaxComplete",[T,v]),--k.active||k.event.trigger("ajaxStop")))}return T},getJSON:function(e,t,n){return k.get(e,t,n,"json")},getScript:function(e,t){return k.get(e,void 0,t,"script")}}),k.each(["get","post"],function(e,i){k[i]=function(e,t,n,r){return m(t)&&(r=r||n,n=t,t=void 0),k.ajax(k.extend({url:e,type:i,dataType:r,data:t,success:n},k.isPlainObject(e)&&e))}}),k._evalUrl=function(e,t){return k.ajax({url:e,type:"GET",dataType:"script",cache:!0,async:!1,global:!1,converters:{"text script":function(){}},dataFilter:function(e){k.globalEval(e,t)}})},k.fn.extend({wrapAll:function(e){var t;return this[0]&&(m(e)&&(e=e.call(this[0])),t=k(e,this[0].ownerDocument).eq(0).clone(!0),this[0].parentNode&&t.insertBefore(this[0]),t.map(function(){var e=this;while(e.firstElementChild)e=e.firstElementChild;return e}).append(this)),this},wrapInner:function(n){return m(n)?this.each(function(e){k(this).wrapInner(n.call(this,e))}):this.each(function(){var e=k(this),t=e.contents();t.length?t.wrapAll(n):e.append(n)})},wrap:function(t){var n=m(t);return this.each(function(e){k(this).wrapAll(n?t.call(this,e):t)})},unwrap:function(e){return this.parent(e).not("body").each(function(){k(this).replaceWith(this.childNodes)}),this}}),k.expr.pseudos.hidden=function(e){return!k.expr.pseudos.visible(e)},k.expr.pseudos.visible=function(e){return!!(e.offsetWidth||e.offsetHeight||e.getClientRects().length)},k.ajaxSettings.xhr=function(){try{return new C.XMLHttpRequest}catch(e){}};var Ut={0:200,1223:204},Xt=k.ajaxSettings.xhr();y.cors=!!Xt&&"withCredentials"in Xt,y.ajax=Xt=!!Xt,k.ajaxTransport(function(i){var o,a;if(y.cors||Xt&&!i.crossDomain)return{send:function(e,t){var n,r=i.xhr();if(r.open(i.type,i.url,i.async,i.username,i.password),i.xhrFields)for(n in i.xhrFields)r[n]=i.xhrFields[n];for(n in i.mimeType&&r.overrideMimeType&&r.overrideMimeType(i.mimeType),i.crossDomain||e["X-Requested-With"]||(e["X-Requested-With"]="XMLHttpRequest"),e)r.setRequestHeader(n,e[n]);o=function(e){return function(){o&&(o=a=r.onload=r.onerror=r.onabort=r.ontimeout=r.onreadystatechange=null,"abort"===e?r.abort():"error"===e?"number"!=typeof r.status?t(0,"error"):t(r.status,r.statusText):t(Ut[r.status]||r.status,r.statusText,"text"!==(r.responseType||"text")||"string"!=typeof r.responseText?{binary:r.response}:{text:r.responseText},r.getAllResponseHeaders()))}},r.onload=o(),a=r.onerror=r.ontimeout=o("error"),void 0!==r.onabort?r.onabort=a:r.onreadystatechange=function(){4===r.readyState&&C.setTimeout(function(){o&&a()})},o=o("abort");try{r.send(i.hasContent&&i.data||null)}catch(e){if(o)throw e}},abort:function(){o&&o()}}}),k.ajaxPrefilter(function(e){e.crossDomain&&(e.contents.script=!1)}),k.ajaxSetup({accepts:{script:"text/javascript, application/javascript, application/ecmascript, application/x-ecmascript"},contents:{script:/\b(?:java|ecma)script\b/},converters:{"text script":function(e){return k.globalEval(e),e}}}),k.ajaxPrefilter("script",function(e){void 0===e.cache&&(e.cache=!1),e.crossDomain&&(e.type="GET")}),k.ajaxTransport("script",function(n){var r,i;if(n.crossDomain||n.scriptAttrs)return{send:function(e,t){r=k("<script>").attr(n.scriptAttrs||{}).prop({charset:n.scriptCharset,src:n.url}).on("load error",i=function(e){r.remove(),i=null,e&&t("error"===e.type?404:200,e.type)}),E.head.appendChild(r[0])},abort:function(){i&&i()}}});var Vt,Gt=[],Yt=/(=)\?(?=&|$)|\?\?/;k.ajaxSetup({jsonp:"callback",jsonpCallback:function(){var e=Gt.pop()||k.expando+"_"+kt++;return this[e]=!0,e}}),k.ajaxPrefilter("json jsonp",function(e,t,n){var r,i,o,a=!1!==e.jsonp&&(Yt.test(e.url)?"url":"string"==typeof e.data&&0===(e.contentType||"").indexOf("application/x-www-form-urlencoded")&&Yt.test(e.data)&&"data");if(a||"jsonp"===e.dataTypes[0])return r=e.jsonpCallback=m(e.jsonpCallback)?e.jsonpCallback():e.jsonpCallback,a?e[a]=e[a].replace(Yt,"$1"+r):!1!==e.jsonp&&(e.url+=(St.test(e.url)?"&":"?")+e.jsonp+"="+r),e.converters["script json"]=function(){return o||k.error(r+" was not called"),o[0]},e.dataTypes[0]="json",i=C[r],C[r]=function(){o=arguments},n.always(function(){void 0===i?k(C).removeProp(r):C[r]=i,e[r]&&(e.jsonpCallback=t.jsonpCallback,Gt.push(r)),o&&m(i)&&i(o[0]),o=i=void 0}),"script"}),y.createHTMLDocument=((Vt=E.implementation.createHTMLDocument("").body).innerHTML="<form></form><form></form>",2===Vt.childNodes.length),k.parseHTML=function(e,t,n){return"string"!=typeof e?[]:("boolean"==typeof t&&(n=t,t=!1),t||(y.createHTMLDocument?((r=(t=E.implementation.createHTMLDocument("")).createElement("base")).href=E.location.href,t.head.appendChild(r)):t=E),o=!n&&[],(i=D.exec(e))?[t.createElement(i[1])]:(i=we([e],t,o),o&&o.length&&k(o).remove(),k.merge([],i.childNodes)));var r,i,o},k.fn.load=function(e,t,n){var r,i,o,a=this,s=e.indexOf(" ");return-1<s&&(r=mt(e.slice(s)),e=e.slice(0,s)),m(t)?(n=t,t=void 0):t&&"object"==typeof t&&(i="POST"),0<a.length&&k.ajax({url:e,type:i||"GET",dataType:"html",data:t}).done(function(e){o=arguments,a.html(r?k("<div>").append(k.parseHTML(e)).find(r):e)}).always(n&&function(e,t){a.each(function(){n.apply(this,o||[e.responseText,t,e])})}),this},k.each(["ajaxStart","ajaxStop","ajaxComplete","ajaxError","ajaxSuccess","ajaxSend"],function(e,t){k.fn[t]=function(e){return this.on(t,e)}}),k.expr.pseudos.animated=function(t){return k.grep(k.timers,function(e){return t===e.elem}).length},k.offset={setOffset:function(e,t,n){var r,i,o,a,s,u,l=k.css(e,"position"),c=k(e),f={};"static"===l&&(e.style.position="relative"),s=c.offset(),o=k.css(e,"top"),u=k.css(e,"left"),("absolute"===l||"fixed"===l)&&-1<(o+u).indexOf("auto")?(a=(r=c.position()).top,i=r.left):(a=parseFloat(o)||0,i=parseFloat(u)||0),m(t)&&(t=t.call(e,n,k.extend({},s))),null!=t.top&&(f.top=t.top-s.top+a),null!=t.left&&(f.left=t.left-s.left+i),"using"in t?t.using.call(e,f):c.css(f)}},k.fn.extend({offset:function(t){if(arguments.length)return void 0===t?this:this.each(function(e){k.offset.setOffset(this,t,e)});var e,n,r=this[0];return r?r.getClientRects().length?(e=r.getBoundingClientRect(),n=r.ownerDocument.defaultView,{top:e.top+n.pageYOffset,left:e.left+n.pageXOffset}):{top:0,left:0}:void 0},position:function(){if(this[0]){var e,t,n,r=this[0],i={top:0,left:0};if("fixed"===k.css(r,"position"))t=r.getBoundingClientRect();else{t=this.offset(),n=r.ownerDocument,e=r.offsetParent||n.documentElement;while(e&&(e===n.body||e===n.documentElement)&&"static"===k.css(e,"position"))e=e.parentNode;e&&e!==r&&1===e.nodeType&&((i=k(e).offset()).top+=k.css(e,"borderTopWidth",!0),i.left+=k.css(e,"borderLeftWidth",!0))}return{top:t.top-i.top-k.css(r,"marginTop",!0),left:t.left-i.left-k.css(r,"marginLeft",!0)}}},offsetParent:function(){return this.map(function(){var e=this.offsetParent;while(e&&"static"===k.css(e,"position"))e=e.offsetParent;return e||ie})}}),k.each({scrollLeft:"pageXOffset",scrollTop:"pageYOffset"},function(t,i){var o="pageYOffset"===i;k.fn[t]=function(e){return _(this,function(e,t,n){var r;if(x(e)?r=e:9===e.nodeType&&(r=e.defaultView),void 0===n)return r?r[i]:e[t];r?r.scrollTo(o?r.pageXOffset:n,o?n:r.pageYOffset):e[t]=n},t,e,arguments.length)}}),k.each(["top","left"],function(e,n){k.cssHooks[n]=ze(y.pixelPosition,function(e,t){if(t)return t=_e(e,n),$e.test(t)?k(e).position()[n]+"px":t})}),k.each({Height:"height",Width:"width"},function(a,s){k.each({padding:"inner"+a,content:s,"":"outer"+a},function(r,o){k.fn[o]=function(e,t){var n=arguments.length&&(r||"boolean"!=typeof e),i=r||(!0===e||!0===t?"margin":"border");return _(this,function(e,t,n){var r;return x(e)?0===o.indexOf("outer")?e["inner"+a]:e.document.documentElement["client"+a]:9===e.nodeType?(r=e.documentElement,Math.max(e.body["scroll"+a],r["scroll"+a],e.body["offset"+a],r["offset"+a],r["client"+a])):void 0===n?k.css(e,t,i):k.style(e,t,n,i)},s,n?e:void 0,n)}})}),k.each("blur focus focusin focusout resize scroll click dblclick mousedown mouseup mousemove mouseover mouseout mouseenter mouseleave change select submit keydown keypress keyup contextmenu".split(" "),function(e,n){k.fn[n]=function(e,t){return 0<arguments.length?this.on(n,null,e,t):this.trigger(n)}}),k.fn.extend({hover:function(e,t){return this.mouseenter(e).mouseleave(t||e)}}),k.fn.extend({bind:function(e,t,n){return this.on(e,null,t,n)},unbind:function(e,t){return this.off(e,null,t)},delegate:function(e,t,n,r){return this.on(t,e,n,r)},undelegate:function(e,t,n){return 1===arguments.length?this.off(e,"**"):this.off(t,e||"**",n)}}),k.proxy=function(e,t){var n,r,i;if("string"==typeof t&&(n=e[t],t=e,e=n),m(e))return r=s.call(arguments,2),(i=function(){return e.apply(t||this,r.concat(s.call(arguments)))}).guid=e.guid=e.guid||k.guid++,i},k.holdReady=function(e){e?k.readyWait++:k.ready(!0)},k.isArray=Array.isArray,k.parseJSON=JSON.parse,k.nodeName=A,k.isFunction=m,k.isWindow=x,k.camelCase=V,k.type=w,k.now=Date.now,k.isNumeric=function(e){var t=k.type(e);return("number"===t||"string"===t)&&!isNaN(e-parseFloat(e))},"function"==typeof define&&define.amd&&define("jquery",[],function(){return k});var Qt=C.jQuery,Jt=C.$;return k.noConflict=function(e){return C.$===k&&(C.$=Jt),e&&C.jQuery===k&&(C.jQuery=Qt),k},e||(C.jQuery=C.$=k),k});
/* jQuery Floating Scrollbar - v0.4 - 02/28/2011 */
					  (function ($) { var win = $(this), html = $('html'), elems = $([]), current, previous, scroller = $('<div id="floating-scrollbar"><div/></div>'), scrollerInner = scroller.children(); scroller.hide().css({ position: 'fixed', bottom: 0, height: '30px', overflowX: 'auto', overflowY: 'hidden' }).scroll(function () { current && current.scrollLeft(scroller.scrollLeft()) }); scrollerInner.css({ border: '1px solid #fff', opacity: 0.01 }); $.fn.floatingScrollbar = function (state) { if (state === false) { elems = elems.not(this); this.unbind('scroll', scrollCurrent); if (!elems.length) { scroller.detach(); win.unbind('resize scroll', update) } } else if (this.length) { if (!elems.length) { win.resize(update).scroll(update) } elems = elems.add(this) } update(); return this }; $.floatingScrollbarUpdate = update; function setState(state) { scroller.toggle(!!state) } function scrollCurrent() { current && scroller.scrollLeft(current.scrollLeft()) } function update() { previous = current; current = null; elems.each(function () { var elem = $(this), top = elem.offset().top, bottom = top + elem.height(), viewportBottom = win.scrollTop() + win.height(), topOffset = 30; if (top + topOffset < viewportBottom && bottom > viewportBottom) { current = elem; return false } }); if (!current) { setState(); return } var scroll = current.scrollLeft(), scrollMax = current.scrollLeft(90019001).scrollLeft(), widthOuter = current.innerWidth(), widthInner = widthOuter + scrollMax; current.scrollLeft(scroll); if (widthInner <= widthOuter) { setState(); return } setState(true); if (!previous || previous[0] !== current[0]) { previous && previous.unbind('scroll', scrollCurrent); current.scroll(scrollCurrent).after(scroller) } scroller.css({ left: current.offset().left - win.scrollLeft(), width: widthOuter }).scrollLeft(scroll); scrollerInner.width(widthInner) } })(jQuery); $(function () { $('.sh .highlight, .sample').floatingScrollbar() });

/* For removig HTML characters from XML */
Decode=function(e){/*! https://mths.be/he v1.2.0 by @mathias | MIT license */ var c="object"==typeof exports&&exports,f="object"==typeof module&&module&&module.exports==c&&module,a="object"==typeof global&&global;(a.global===a||a.window===a)&&(e=a);var i=/&#(?:[xX][^a-fA-F0-9]|[^0-9xX])/,j=/&(CounterClockwiseContourIntegral|DoubleLongLeftRightArrow|ClockwiseContourIntegral|NotNestedGreaterGreater|NotSquareSupersetEqual|DiacriticalDoubleAcute|NotRightTriangleEqual|NotSucceedsSlantEqual|NotPrecedesSlantEqual|CloseCurlyDoubleQuote|NegativeVeryThinSpace|DoubleContourIntegral|FilledVerySmallSquare|CapitalDifferentialD|OpenCurlyDoubleQuote|EmptyVerySmallSquare|NestedGreaterGreater|DoubleLongRightArrow|NotLeftTriangleEqual|NotGreaterSlantEqual|ReverseUpEquilibrium|DoubleLeftRightArrow|NotSquareSubsetEqual|NotDoubleVerticalBar|RightArrowLeftArrow|NotGreaterFullEqual|NotRightTriangleBar|SquareSupersetEqual|DownLeftRightVector|DoubleLongLeftArrow|leftrightsquigarrow|LeftArrowRightArrow|NegativeMediumSpace|blacktriangleright|RightDownVectorBar|PrecedesSlantEqual|RightDoubleBracket|SucceedsSlantEqual|NotLeftTriangleBar|RightTriangleEqual|SquareIntersection|RightDownTeeVector|ReverseEquilibrium|NegativeThickSpace|longleftrightarrow|Longleftrightarrow|LongLeftRightArrow|DownRightTeeVector|DownRightVectorBar|GreaterSlantEqual|SquareSubsetEqual|LeftDownVectorBar|LeftDoubleBracket|VerticalSeparator|rightleftharpoons|NotGreaterGreater|NotSquareSuperset|blacktriangleleft|blacktriangledown|NegativeThinSpace|LeftDownTeeVector|NotLessSlantEqual|leftrightharpoons|DoubleUpDownArrow|DoubleVerticalBar|LeftTriangleEqual|FilledSmallSquare|twoheadrightarrow|NotNestedLessLess|DownLeftTeeVector|DownLeftVectorBar|RightAngleBracket|NotTildeFullEqual|NotReverseElement|RightUpDownVector|DiacriticalTilde|NotSucceedsTilde|circlearrowright|NotPrecedesEqual|rightharpoondown|DoubleRightArrow|NotSucceedsEqual|NonBreakingSpace|NotRightTriangle|LessEqualGreater|RightUpTeeVector|LeftAngleBracket|GreaterFullEqual|DownArrowUpArrow|RightUpVectorBar|twoheadleftarrow|GreaterEqualLess|downharpoonright|RightTriangleBar|ntrianglerighteq|NotSupersetEqual|LeftUpDownVector|DiacriticalAcute|rightrightarrows|vartriangleright|UpArrowDownArrow|DiacriticalGrave|UnderParenthesis|EmptySmallSquare|LeftUpVectorBar|leftrightarrows|DownRightVector|downharpoonleft|trianglerighteq|ShortRightArrow|OverParenthesis|DoubleLeftArrow|DoubleDownArrow|NotSquareSubset|bigtriangledown|ntrianglelefteq|UpperRightArrow|curvearrowright|vartriangleleft|NotLeftTriangle|nleftrightarrow|LowerRightArrow|NotHumpDownHump|NotGreaterTilde|rightthreetimes|LeftUpTeeVector|NotGreaterEqual|straightepsilon|LeftTriangleBar|rightsquigarrow|ContourIntegral|rightleftarrows|CloseCurlyQuote|RightDownVector|LeftRightVector|nLeftrightarrow|leftharpoondown|circlearrowleft|SquareSuperset|OpenCurlyQuote|hookrightarrow|HorizontalLine|DiacriticalDot|NotLessGreater|ntriangleright|DoubleRightTee|InvisibleComma|InvisibleTimes|LowerLeftArrow|DownLeftVector|NotSubsetEqual|curvearrowleft|trianglelefteq|NotVerticalBar|TildeFullEqual|downdownarrows|NotGreaterLess|RightTeeVector|ZeroWidthSpace|looparrowright|LongRightArrow|doublebarwedge|ShortLeftArrow|ShortDownArrow|RightVectorBar|GreaterGreater|ReverseElement|rightharpoonup|LessSlantEqual|leftthreetimes|upharpoonright|rightarrowtail|LeftDownVector|Longrightarrow|NestedLessLess|UpperLeftArrow|nshortparallel|leftleftarrows|leftrightarrow|Leftrightarrow|LeftRightArrow|longrightarrow|upharpoonleft|RightArrowBar|ApplyFunction|LeftTeeVector|leftarrowtail|NotEqualTilde|varsubsetneqq|varsupsetneqq|RightTeeArrow|SucceedsEqual|SucceedsTilde|LeftVectorBar|SupersetEqual|hookleftarrow|DifferentialD|VerticalTilde|VeryThinSpace|blacktriangle|bigtriangleup|LessFullEqual|divideontimes|leftharpoonup|UpEquilibrium|ntriangleleft|RightTriangle|measuredangle|shortparallel|longleftarrow|Longleftarrow|LongLeftArrow|DoubleLeftTee|Poincareplane|PrecedesEqual|triangleright|DoubleUpArrow|RightUpVector|fallingdotseq|looparrowleft|PrecedesTilde|NotTildeEqual|NotTildeTilde|smallsetminus|Proportional|triangleleft|triangledown|UnderBracket|NotHumpEqual|exponentiale|ExponentialE|NotLessTilde|HilbertSpace|RightCeiling|blacklozenge|varsupsetneq|HumpDownHump|GreaterEqual|VerticalLine|LeftTeeArrow|NotLessEqual|DownTeeArrow|LeftTriangle|varsubsetneq|Intersection|NotCongruent|DownArrowBar|LeftUpVector|LeftArrowBar|risingdotseq|GreaterTilde|RoundImplies|SquareSubset|ShortUpArrow|NotSuperset|quaternions|precnapprox|backepsilon|preccurlyeq|OverBracket|blacksquare|MediumSpace|VerticalBar|circledcirc|circleddash|CircleMinus|CircleTimes|LessGreater|curlyeqprec|curlyeqsucc|diamondsuit|UpDownArrow|Updownarrow|RuleDelayed|Rrightarrow|updownarrow|RightVector|nRightarrow|nrightarrow|eqslantless|LeftCeiling|Equilibrium|SmallCircle|expectation|NotSucceeds|thickapprox|GreaterLess|SquareUnion|NotPrecedes|NotLessLess|straightphi|succnapprox|succcurlyeq|SubsetEqual|sqsupseteq|Proportion|Laplacetrf|ImaginaryI|supsetneqq|NotGreater|gtreqqless|NotElement|ThickSpace|TildeEqual|TildeTilde|Fouriertrf|rmoustache|EqualTilde|eqslantgtr|UnderBrace|LeftVector|UpArrowBar|nLeftarrow|nsubseteqq|subsetneqq|nsupseteqq|nleftarrow|succapprox|lessapprox|UpTeeArrow|upuparrows|curlywedge|lesseqqgtr|varepsilon|varnothing|RightFloor|complement|CirclePlus|sqsubseteq|Lleftarrow|circledast|RightArrow|Rightarrow|rightarrow|lmoustache|Bernoullis|precapprox|mapstoleft|mapstodown|longmapsto|dotsquare|downarrow|DoubleDot|nsubseteq|supsetneq|leftarrow|nsupseteq|subsetneq|ThinSpace|ngeqslant|subseteqq|HumpEqual|NotSubset|triangleq|NotCupCap|lesseqgtr|heartsuit|TripleDot|Leftarrow|Coproduct|Congruent|varpropto|complexes|gvertneqq|LeftArrow|LessTilde|supseteqq|MinusPlus|CircleDot|nleqslant|NotExists|gtreqless|nparallel|UnionPlus|LeftFloor|checkmark|CenterDot|centerdot|Mellintrf|gtrapprox|bigotimes|OverBrace|spadesuit|therefore|pitchfork|rationals|PlusMinus|Backslash|Therefore|DownBreve|backsimeq|backprime|DownArrow|nshortmid|Downarrow|lvertneqq|eqvparsl|imagline|imagpart|infintie|integers|Integral|intercal|LessLess|Uarrocir|intlarhk|sqsupset|angmsdaf|sqsubset|llcorner|vartheta|cupbrcap|lnapprox|Superset|SuchThat|succnsim|succneqq|angmsdag|biguplus|curlyvee|trpezium|Succeeds|NotTilde|bigwedge|angmsdah|angrtvbd|triminus|cwconint|fpartint|lrcorner|smeparsl|subseteq|urcorner|lurdshar|laemptyv|DDotrahd|approxeq|ldrushar|awconint|mapstoup|backcong|shortmid|triangle|geqslant|gesdotol|timesbar|circledR|circledS|setminus|multimap|naturals|scpolint|ncongdot|RightTee|boxminus|gnapprox|boxtimes|andslope|thicksim|angmsdaa|varsigma|cirfnint|rtriltri|angmsdab|rppolint|angmsdac|barwedge|drbkarow|clubsuit|thetasym|bsolhsub|capbrcup|dzigrarr|doteqdot|DotEqual|dotminus|UnderBar|NotEqual|realpart|otimesas|ulcorner|hksearow|hkswarow|parallel|PartialD|elinters|emptyset|plusacir|bbrktbrk|angmsdad|pointint|bigoplus|angmsdae|Precedes|bigsqcup|varkappa|notindot|supseteq|precneqq|precnsim|profalar|profline|profsurf|leqslant|lesdotor|raemptyv|subplus|notnivb|notnivc|subrarr|zigrarr|vzigzag|submult|subedot|Element|between|cirscir|larrbfs|larrsim|lotimes|lbrksld|lbrkslu|lozenge|ldrdhar|dbkarow|bigcirc|epsilon|simrarr|simplus|ltquest|Epsilon|luruhar|gtquest|maltese|npolint|eqcolon|npreceq|bigodot|ddagger|gtrless|bnequiv|harrcir|ddotseq|equivDD|backsim|demptyv|nsqsube|nsqsupe|Upsilon|nsubset|upsilon|minusdu|nsucceq|swarrow|nsupset|coloneq|searrow|boxplus|napprox|natural|asympeq|alefsym|congdot|nearrow|bigstar|diamond|supplus|tritime|LeftTee|nvinfin|triplus|NewLine|nvltrie|nvrtrie|nwarrow|nexists|Diamond|ruluhar|Implies|supmult|angzarr|suplarr|suphsub|questeq|because|digamma|Because|olcross|bemptyv|omicron|Omicron|rotimes|NoBreak|intprod|angrtvb|orderof|uwangle|suphsol|lesdoto|orslope|DownTee|realine|cudarrl|rdldhar|OverBar|supedot|lessdot|supdsub|topfork|succsim|rbrkslu|rbrksld|pertenk|cudarrr|isindot|planckh|lessgtr|pluscir|gesdoto|plussim|plustwo|lesssim|cularrp|rarrsim|Cayleys|notinva|notinvb|notinvc|UpArrow|Uparrow|uparrow|NotLess|dwangle|precsim|Product|curarrm|Cconint|dotplus|rarrbfs|ccupssm|Cedilla|cemptyv|notniva|quatint|frac35|frac38|frac45|frac56|frac58|frac78|tridot|xoplus|gacute|gammad|Gammad|lfisht|lfloor|bigcup|sqsupe|gbreve|Gbreve|lharul|sqsube|sqcups|Gcedil|apacir|llhard|lmidot|Lmidot|lmoust|andand|sqcaps|approx|Abreve|spades|circeq|tprime|divide|topcir|Assign|topbot|gesdot|divonx|xuplus|timesd|gesles|atilde|solbar|SOFTcy|loplus|timesb|lowast|lowbar|dlcorn|dlcrop|softcy|dollar|lparlt|thksim|lrhard|Atilde|lsaquo|smashp|bigvee|thinsp|wreath|bkarow|lsquor|lstrok|Lstrok|lthree|ltimes|ltlarr|DotDot|simdot|ltrPar|weierp|xsqcup|angmsd|sigmav|sigmaf|zeetrf|Zcaron|zcaron|mapsto|vsupne|thetav|cirmid|marker|mcomma|Zacute|vsubnE|there4|gtlPar|vsubne|bottom|gtrarr|SHCHcy|shchcy|midast|midcir|middot|minusb|minusd|gtrdot|bowtie|sfrown|mnplus|models|colone|seswar|Colone|mstpos|searhk|gtrsim|nacute|Nacute|boxbox|telrec|hairsp|Tcedil|nbumpe|scnsim|ncaron|Ncaron|ncedil|Ncedil|hamilt|Scedil|nearhk|hardcy|HARDcy|tcedil|Tcaron|commat|nequiv|nesear|tcaron|target|hearts|nexist|varrho|scedil|Scaron|scaron|hellip|Sacute|sacute|hercon|swnwar|compfn|rtimes|rthree|rsquor|rsaquo|zacute|wedgeq|homtht|barvee|barwed|Barwed|rpargt|horbar|conint|swarhk|roplus|nltrie|hslash|hstrok|Hstrok|rmoust|Conint|bprime|hybull|hyphen|iacute|Iacute|supsup|supsub|supsim|varphi|coprod|brvbar|agrave|Supset|supset|igrave|Igrave|notinE|Agrave|iiiint|iinfin|copysr|wedbar|Verbar|vangrt|becaus|incare|verbar|inodot|bullet|drcorn|intcal|drcrop|cularr|vellip|Utilde|bumpeq|cupcap|dstrok|Dstrok|CupCap|cupcup|cupdot|eacute|Eacute|supdot|iquest|easter|ecaron|Ecaron|ecolon|isinsv|utilde|itilde|Itilde|curarr|succeq|Bumpeq|cacute|ulcrop|nparsl|Cacute|nprcue|egrave|Egrave|nrarrc|nrarrw|subsup|subsub|nrtrie|jsercy|nsccue|Jsercy|kappav|kcedil|Kcedil|subsim|ulcorn|nsimeq|egsdot|veebar|kgreen|capand|elsdot|Subset|subset|curren|aacute|lacute|Lacute|emptyv|ntilde|Ntilde|lagran|lambda|Lambda|capcap|Ugrave|langle|subdot|emsp13|numero|emsp14|nvdash|nvDash|nVdash|nVDash|ugrave|ufisht|nvHarr|larrfs|nvlArr|larrhk|larrlp|larrpl|nvrArr|Udblac|nwarhk|larrtl|nwnear|oacute|Oacute|latail|lAtail|sstarf|lbrace|odblac|Odblac|lbrack|udblac|odsold|eparsl|lcaron|Lcaron|ograve|Ograve|lcedil|Lcedil|Aacute|ssmile|ssetmn|squarf|ldquor|capcup|ominus|cylcty|rharul|eqcirc|dagger|rfloor|rfisht|Dagger|daleth|equals|origof|capdot|equest|dcaron|Dcaron|rdquor|oslash|Oslash|otilde|Otilde|otimes|Otimes|urcrop|Ubreve|ubreve|Yacute|Uacute|uacute|Rcedil|rcedil|urcorn|parsim|Rcaron|Vdashl|rcaron|Tstrok|percnt|period|permil|Exists|yacute|rbrack|rbrace|phmmat|ccaron|Ccaron|planck|ccedil|plankv|tstrok|female|plusdo|plusdu|ffilig|plusmn|ffllig|Ccedil|rAtail|dfisht|bernou|ratail|Rarrtl|rarrtl|angsph|rarrpl|rarrlp|rarrhk|xwedge|xotime|forall|ForAll|Vvdash|vsupnE|preceq|bigcap|frac12|frac13|frac14|primes|rarrfs|prnsim|frac15|Square|frac16|square|lesdot|frac18|frac23|propto|prurel|rarrap|rangle|puncsp|frac25|Racute|qprime|racute|lesges|frac34|abreve|AElig|eqsim|utdot|setmn|urtri|Equal|Uring|seArr|uring|searr|dashv|Dashv|mumap|nabla|iogon|Iogon|sdote|sdotb|scsim|napid|napos|equiv|natur|Acirc|dblac|erarr|nbump|iprod|erDot|ucirc|awint|esdot|angrt|ncong|isinE|scnap|Scirc|scirc|ndash|isins|Ubrcy|nearr|neArr|isinv|nedot|ubrcy|acute|Ycirc|iukcy|Iukcy|xutri|nesim|caret|jcirc|Jcirc|caron|twixt|ddarr|sccue|exist|jmath|sbquo|ngeqq|angst|ccaps|lceil|ngsim|UpTee|delta|Delta|rtrif|nharr|nhArr|nhpar|rtrie|jukcy|Jukcy|kappa|rsquo|Kappa|nlarr|nlArr|TSHcy|rrarr|aogon|Aogon|fflig|xrarr|tshcy|ccirc|nleqq|filig|upsih|nless|dharl|nlsim|fjlig|ropar|nltri|dharr|robrk|roarr|fllig|fltns|roang|rnmid|subnE|subne|lAarr|trisb|Ccirc|acirc|ccups|blank|VDash|forkv|Vdash|langd|cedil|blk12|blk14|laquo|strns|diams|notin|vDash|larrb|blk34|block|disin|uplus|vdash|vBarv|aelig|starf|Wedge|check|xrArr|lates|lbarr|lBarr|notni|lbbrk|bcong|frasl|lbrke|frown|vrtri|vprop|vnsup|gamma|Gamma|wedge|xodot|bdquo|srarr|doteq|ldquo|boxdl|boxdL|gcirc|Gcirc|boxDl|boxDL|boxdr|boxdR|boxDr|TRADE|trade|rlhar|boxDR|vnsub|npart|vltri|rlarr|boxhd|boxhD|nprec|gescc|nrarr|nrArr|boxHd|boxHD|boxhu|boxhU|nrtri|boxHu|clubs|boxHU|times|colon|Colon|gimel|xlArr|Tilde|nsime|tilde|nsmid|nspar|THORN|thorn|xlarr|nsube|nsubE|thkap|xhArr|comma|nsucc|boxul|boxuL|nsupe|nsupE|gneqq|gnsim|boxUl|boxUL|grave|boxur|boxuR|boxUr|boxUR|lescc|angle|bepsi|boxvh|varpi|boxvH|numsp|Theta|gsime|gsiml|theta|boxVh|boxVH|boxvl|gtcir|gtdot|boxvL|boxVl|boxVL|crarr|cross|Cross|nvsim|boxvr|nwarr|nwArr|sqsup|dtdot|Uogon|lhard|lharu|dtrif|ocirc|Ocirc|lhblk|duarr|odash|sqsub|Hacek|sqcup|llarr|duhar|oelig|OElig|ofcir|boxvR|uogon|lltri|boxVr|csube|uuarr|ohbar|csupe|ctdot|olarr|olcir|harrw|oline|sqcap|omacr|Omacr|omega|Omega|boxVR|aleph|lneqq|lnsim|loang|loarr|rharu|lobrk|hcirc|operp|oplus|rhard|Hcirc|orarr|Union|order|ecirc|Ecirc|cuepr|szlig|cuesc|breve|reals|eDDot|Breve|hoarr|lopar|utrif|rdquo|Umacr|umacr|efDot|swArr|ultri|alpha|rceil|ovbar|swarr|Wcirc|wcirc|smtes|smile|bsemi|lrarr|aring|parsl|lrhar|bsime|uhblk|lrtri|cupor|Aring|uharr|uharl|slarr|rbrke|bsolb|lsime|rbbrk|RBarr|lsimg|phone|rBarr|rbarr|icirc|lsquo|Icirc|emacr|Emacr|ratio|simne|plusb|simlE|simgE|simeq|pluse|ltcir|ltdot|empty|xharr|xdtri|iexcl|Alpha|ltrie|rarrw|pound|ltrif|xcirc|bumpe|prcue|bumpE|asymp|amacr|cuvee|Sigma|sigma|iiint|udhar|iiota|ijlig|IJlig|supnE|imacr|Imacr|prime|Prime|image|prnap|eogon|Eogon|rarrc|mdash|mDDot|cuwed|imath|supne|imped|Amacr|udarr|prsim|micro|rarrb|cwint|raquo|infin|eplus|range|rangd|Ucirc|radic|minus|amalg|veeeq|rAarr|epsiv|ycirc|quest|sharp|quot|zwnj|Qscr|race|qscr|Qopf|qopf|qint|rang|Rang|Zscr|zscr|Zopf|zopf|rarr|rArr|Rarr|Pscr|pscr|prop|prod|prnE|prec|ZHcy|zhcy|prap|Zeta|zeta|Popf|popf|Zdot|plus|zdot|Yuml|yuml|phiv|YUcy|yucy|Yscr|yscr|perp|Yopf|yopf|part|para|YIcy|Ouml|rcub|yicy|YAcy|rdca|ouml|osol|Oscr|rdsh|yacy|real|oscr|xvee|andd|rect|andv|Xscr|oror|ordm|ordf|xscr|ange|aopf|Aopf|rHar|Xopf|opar|Oopf|xopf|xnis|rhov|oopf|omid|xmap|oint|apid|apos|ogon|ascr|Ascr|odot|odiv|xcup|xcap|ocir|oast|nvlt|nvle|nvgt|nvge|nvap|Wscr|wscr|auml|ntlg|ntgl|nsup|nsub|nsim|Nscr|nscr|nsce|Wopf|ring|npre|wopf|npar|Auml|Barv|bbrk|Nopf|nopf|nmid|nLtv|beta|ropf|Ropf|Beta|beth|nles|rpar|nleq|bnot|bNot|nldr|NJcy|rscr|Rscr|Vscr|vscr|rsqb|njcy|bopf|nisd|Bopf|rtri|Vopf|nGtv|ngtr|vopf|boxh|boxH|boxv|nges|ngeq|boxV|bscr|scap|Bscr|bsim|Vert|vert|bsol|bull|bump|caps|cdot|ncup|scnE|ncap|nbsp|napE|Cdot|cent|sdot|Vbar|nang|vBar|chcy|Mscr|mscr|sect|semi|CHcy|Mopf|mopf|sext|circ|cire|mldr|mlcp|cirE|comp|shcy|SHcy|vArr|varr|cong|copf|Copf|copy|COPY|malt|male|macr|lvnE|cscr|ltri|sime|ltcc|simg|Cscr|siml|csub|Uuml|lsqb|lsim|uuml|csup|Lscr|lscr|utri|smid|lpar|cups|smte|lozf|darr|Lopf|Uscr|solb|lopf|sopf|Sopf|lneq|uscr|spar|dArr|lnap|Darr|dash|Sqrt|LJcy|ljcy|lHar|dHar|Upsi|upsi|diam|lesg|djcy|DJcy|leqq|dopf|Dopf|dscr|Dscr|dscy|ldsh|ldca|squf|DScy|sscr|Sscr|dsol|lcub|late|star|Star|Uopf|Larr|lArr|larr|uopf|dtri|dzcy|sube|subE|Lang|lang|Kscr|kscr|Kopf|kopf|KJcy|kjcy|KHcy|khcy|DZcy|ecir|edot|eDot|Jscr|jscr|succ|Jopf|jopf|Edot|uHar|emsp|ensp|Iuml|iuml|eopf|isin|Iscr|iscr|Eopf|epar|sung|epsi|escr|sup1|sup2|sup3|Iota|iota|supe|supE|Iopf|iopf|IOcy|iocy|Escr|esim|Esim|imof|Uarr|QUOT|uArr|uarr|euml|IEcy|iecy|Idot|Euml|euro|excl|Hscr|hscr|Hopf|hopf|TScy|tscy|Tscr|hbar|tscr|flat|tbrk|fnof|hArr|harr|half|fopf|Fopf|tdot|gvnE|fork|trie|gtcc|fscr|Fscr|gdot|gsim|Gscr|gscr|Gopf|gopf|gneq|Gdot|tosa|gnap|Topf|topf|geqq|toea|GJcy|gjcy|tint|gesl|mid|Sfr|ggg|top|ges|gla|glE|glj|geq|gne|gEl|gel|gnE|Gcy|gcy|gap|Tfr|tfr|Tcy|tcy|Hat|Tau|Ffr|tau|Tab|hfr|Hfr|ffr|Fcy|fcy|icy|Icy|iff|ETH|eth|ifr|Ifr|Eta|eta|int|Int|Sup|sup|ucy|Ucy|Sum|sum|jcy|ENG|ufr|Ufr|eng|Jcy|jfr|els|ell|egs|Efr|efr|Jfr|uml|kcy|Kcy|Ecy|ecy|kfr|Kfr|lap|Sub|sub|lat|lcy|Lcy|leg|Dot|dot|lEg|leq|les|squ|div|die|lfr|Lfr|lgE|Dfr|dfr|Del|deg|Dcy|dcy|lne|lnE|sol|loz|smt|Cup|lrm|cup|lsh|Lsh|sim|shy|map|Map|mcy|Mcy|mfr|Mfr|mho|gfr|Gfr|sfr|cir|Chi|chi|nap|Cfr|vcy|Vcy|cfr|Scy|scy|ncy|Ncy|vee|Vee|Cap|cap|nfr|scE|sce|Nfr|nge|ngE|nGg|vfr|Vfr|ngt|bot|nGt|nis|niv|Rsh|rsh|nle|nlE|bne|Bfr|bfr|nLl|nlt|nLt|Bcy|bcy|not|Not|rlm|wfr|Wfr|npr|nsc|num|ocy|ast|Ocy|ofr|xfr|Xfr|Ofr|ogt|ohm|apE|olt|Rho|ape|rho|Rfr|rfr|ord|REG|ang|reg|orv|And|and|AMP|Rcy|amp|Afr|ycy|Ycy|yen|yfr|Yfr|rcy|par|pcy|Pcy|pfr|Pfr|phi|Phi|afr|Acy|acy|zcy|Zcy|piv|acE|acd|zfr|Zfr|pre|prE|psi|Psi|qfr|Qfr|zwj|Or|ge|Gg|gt|gg|el|oS|lt|Lt|LT|Re|lg|gl|eg|ne|Im|it|le|DD|wp|wr|nu|Nu|dd|lE|Sc|sc|pi|Pi|ee|af|ll|Ll|rx|gE|xi|pm|Xi|ic|pr|Pr|in|ni|mp|mu|ac|Mu|or|ap|Gt|GT|ii);|&(Aacute|Agrave|Atilde|Ccedil|Eacute|Egrave|Iacute|Igrave|Ntilde|Oacute|Ograve|Oslash|Otilde|Uacute|Ugrave|Yacute|aacute|agrave|atilde|brvbar|ccedil|curren|divide|eacute|egrave|frac12|frac14|frac34|iacute|igrave|iquest|middot|ntilde|oacute|ograve|oslash|otilde|plusmn|uacute|ugrave|yacute|AElig|Acirc|Aring|Ecirc|Icirc|Ocirc|THORN|Ucirc|acirc|acute|aelig|aring|cedil|ecirc|icirc|iexcl|laquo|micro|ocirc|pound|raquo|szlig|thorn|times|ucirc|Auml|COPY|Euml|Iuml|Ouml|QUOT|Uuml|auml|cent|copy|euml|iuml|macr|nbsp|ordf|ordm|ouml|para|quot|sect|sup1|sup2|sup3|uuml|yuml|AMP|ETH|REG|amp|deg|eth|not|reg|shy|uml|yen|GT|LT|gt|lt)(?!;)([=a-zA-Z0-9]?)|&#([0-9]+)(;?)|&#[xX]([a-fA-F0-9]+)(;?)|&([0-9a-zA-Z]+)/g,k={aacute:"\xe1",Aacute:"\xc1",abreve:"\u0103",Abreve:"\u0102",ac:"\u223E",acd:"\u223F",acE:"\u223E\u0333",acirc:"\xe2",Acirc:"\xc2",acute:"\xb4",acy:"\u0430",Acy:"\u0410",aelig:"\xe6",AElig:"\xc6",af:"\u2061",afr:"\uD835\uDD1E",Afr:"\uD835\uDD04",agrave:"\xe0",Agrave:"\xc0",alefsym:"\u2135",aleph:"\u2135",alpha:"\u03B1",Alpha:"\u0391",amacr:"\u0101",Amacr:"\u0100",amalg:"\u2A3F",amp:"&",AMP:"&",and:"\u2227",And:"\u2A53",andand:"\u2A55",andd:"\u2A5C",andslope:"\u2A58",andv:"\u2A5A",ang:"\u2220",ange:"\u29A4",angle:"\u2220",angmsd:"\u2221",angmsdaa:"\u29A8",angmsdab:"\u29A9",angmsdac:"\u29AA",angmsdad:"\u29AB",angmsdae:"\u29AC",angmsdaf:"\u29AD",angmsdag:"\u29AE",angmsdah:"\u29AF",angrt:"\u221F",angrtvb:"\u22BE",angrtvbd:"\u299D",angsph:"\u2222",angst:"\xc5",angzarr:"\u237C",aogon:"\u0105",Aogon:"\u0104",aopf:"\uD835\uDD52",Aopf:"\uD835\uDD38",ap:"\u2248",apacir:"\u2A6F",ape:"\u224A",apE:"\u2A70",apid:"\u224B",apos:"'",ApplyFunction:"\u2061",approx:"\u2248",approxeq:"\u224A",aring:"\xe5",Aring:"\xc5",ascr:"\uD835\uDCB6",Ascr:"\uD835\uDC9C",Assign:"\u2254",ast:"*",asymp:"\u2248",asympeq:"\u224D",atilde:"\xe3",Atilde:"\xc3",auml:"\xe4",Auml:"\xc4",awconint:"\u2233",awint:"\u2A11",backcong:"\u224C",backepsilon:"\u03F6",backprime:"\u2035",backsim:"\u223D",backsimeq:"\u22CD",Backslash:"\u2216",Barv:"\u2AE7",barvee:"\u22BD",barwed:"\u2305",Barwed:"\u2306",barwedge:"\u2305",bbrk:"\u23B5",bbrktbrk:"\u23B6",bcong:"\u224C",bcy:"\u0431",Bcy:"\u0411",bdquo:"\u201E",becaus:"\u2235",because:"\u2235",Because:"\u2235",bemptyv:"\u29B0",bepsi:"\u03F6",bernou:"\u212C",Bernoullis:"\u212C",beta:"\u03B2",Beta:"\u0392",beth:"\u2136",between:"\u226C",bfr:"\uD835\uDD1F",Bfr:"\uD835\uDD05",bigcap:"\u22C2",bigcirc:"\u25EF",bigcup:"\u22C3",bigodot:"\u2A00",bigoplus:"\u2A01",bigotimes:"\u2A02",bigsqcup:"\u2A06",bigstar:"\u2605",bigtriangledown:"\u25BD",bigtriangleup:"\u25B3",biguplus:"\u2A04",bigvee:"\u22C1",bigwedge:"\u22C0",bkarow:"\u290D",blacklozenge:"\u29EB",blacksquare:"\u25AA",blacktriangle:"\u25B4",blacktriangledown:"\u25BE",blacktriangleleft:"\u25C2",blacktriangleright:"\u25B8",blank:"\u2423",blk12:"\u2592",blk14:"\u2591",blk34:"\u2593",block:"\u2588",bne:"=\u20E5",bnequiv:"\u2261\u20E5",bnot:"\u2310",bNot:"\u2AED",bopf:"\uD835\uDD53",Bopf:"\uD835\uDD39",bot:"\u22A5",bottom:"\u22A5",bowtie:"\u22C8",boxbox:"\u29C9",boxdl:"\u2510",boxdL:"\u2555",boxDl:"\u2556",boxDL:"\u2557",boxdr:"\u250C",boxdR:"\u2552",boxDr:"\u2553",boxDR:"\u2554",boxh:"\u2500",boxH:"\u2550",boxhd:"\u252C",boxhD:"\u2565",boxHd:"\u2564",boxHD:"\u2566",boxhu:"\u2534",boxhU:"\u2568",boxHu:"\u2567",boxHU:"\u2569",boxminus:"\u229F",boxplus:"\u229E",boxtimes:"\u22A0",boxul:"\u2518",boxuL:"\u255B",boxUl:"\u255C",boxUL:"\u255D",boxur:"\u2514",boxuR:"\u2558",boxUr:"\u2559",boxUR:"\u255A",boxv:"\u2502",boxV:"\u2551",boxvh:"\u253C",boxvH:"\u256A",boxVh:"\u256B",boxVH:"\u256C",boxvl:"\u2524",boxvL:"\u2561",boxVl:"\u2562",boxVL:"\u2563",boxvr:"\u251C",boxvR:"\u255E",boxVr:"\u255F",boxVR:"\u2560",bprime:"\u2035",breve:"\u02D8",Breve:"\u02D8",brvbar:"\xa6",bscr:"\uD835\uDCB7",Bscr:"\u212C",bsemi:"\u204F",bsim:"\u223D",bsime:"\u22CD",bsol:"\\",bsolb:"\u29C5",bsolhsub:"\u27C8",bull:"\u2022",bullet:"\u2022",bump:"\u224E",bumpe:"\u224F",bumpE:"\u2AAE",bumpeq:"\u224F",Bumpeq:"\u224E",cacute:"\u0107",Cacute:"\u0106",cap:"\u2229",Cap:"\u22D2",capand:"\u2A44",capbrcup:"\u2A49",capcap:"\u2A4B",capcup:"\u2A47",capdot:"\u2A40",CapitalDifferentialD:"\u2145",caps:"\u2229\uFE00",caret:"\u2041",caron:"\u02C7",Cayleys:"\u212D",ccaps:"\u2A4D",ccaron:"\u010D",Ccaron:"\u010C",ccedil:"\xe7",Ccedil:"\xc7",ccirc:"\u0109",Ccirc:"\u0108",Cconint:"\u2230",ccups:"\u2A4C",ccupssm:"\u2A50",cdot:"\u010B",Cdot:"\u010A",cedil:"\xb8",Cedilla:"\xb8",cemptyv:"\u29B2",cent:"\xa2",centerdot:"\xb7",CenterDot:"\xb7",cfr:"\uD835\uDD20",Cfr:"\u212D",chcy:"\u0447",CHcy:"\u0427",check:"\u2713",checkmark:"\u2713",chi:"\u03C7",Chi:"\u03A7",cir:"\u25CB",circ:"\u02C6",circeq:"\u2257",circlearrowleft:"\u21BA",circlearrowright:"\u21BB",circledast:"\u229B",circledcirc:"\u229A",circleddash:"\u229D",CircleDot:"\u2299",circledR:"\xae",circledS:"\u24C8",CircleMinus:"\u2296",CirclePlus:"\u2295",CircleTimes:"\u2297",cire:"\u2257",cirE:"\u29C3",cirfnint:"\u2A10",cirmid:"\u2AEF",cirscir:"\u29C2",ClockwiseContourIntegral:"\u2232",CloseCurlyDoubleQuote:"\u201D",CloseCurlyQuote:"\u2019",clubs:"\u2663",clubsuit:"\u2663",colon:":",Colon:"\u2237",colone:"\u2254",Colone:"\u2A74",coloneq:"\u2254",comma:",",commat:"@",comp:"\u2201",compfn:"\u2218",complement:"\u2201",complexes:"\u2102",cong:"\u2245",congdot:"\u2A6D",Congruent:"\u2261",conint:"\u222E",Conint:"\u222F",ContourIntegral:"\u222E",copf:"\uD835\uDD54",Copf:"\u2102",coprod:"\u2210",Coproduct:"\u2210",copy:"\xa9",COPY:"\xa9",copysr:"\u2117",CounterClockwiseContourIntegral:"\u2233",crarr:"\u21B5",cross:"\u2717",Cross:"\u2A2F",cscr:"\uD835\uDCB8",Cscr:"\uD835\uDC9E",csub:"\u2ACF",csube:"\u2AD1",csup:"\u2AD0",csupe:"\u2AD2",ctdot:"\u22EF",cudarrl:"\u2938",cudarrr:"\u2935",cuepr:"\u22DE",cuesc:"\u22DF",cularr:"\u21B6",cularrp:"\u293D",cup:"\u222A",Cup:"\u22D3",cupbrcap:"\u2A48",cupcap:"\u2A46",CupCap:"\u224D",cupcup:"\u2A4A",cupdot:"\u228D",cupor:"\u2A45",cups:"\u222A\uFE00",curarr:"\u21B7",curarrm:"\u293C",curlyeqprec:"\u22DE",curlyeqsucc:"\u22DF",curlyvee:"\u22CE",curlywedge:"\u22CF",curren:"\xa4",curvearrowleft:"\u21B6",curvearrowright:"\u21B7",cuvee:"\u22CE",cuwed:"\u22CF",cwconint:"\u2232",cwint:"\u2231",cylcty:"\u232D",dagger:"\u2020",Dagger:"\u2021",daleth:"\u2138",darr:"\u2193",dArr:"\u21D3",Darr:"\u21A1",dash:"\u2010",dashv:"\u22A3",Dashv:"\u2AE4",dbkarow:"\u290F",dblac:"\u02DD",dcaron:"\u010F",Dcaron:"\u010E",dcy:"\u0434",Dcy:"\u0414",dd:"\u2146",DD:"\u2145",ddagger:"\u2021",ddarr:"\u21CA",DDotrahd:"\u2911",ddotseq:"\u2A77",deg:"\xb0",Del:"\u2207",delta:"\u03B4",Delta:"\u0394",demptyv:"\u29B1",dfisht:"\u297F",dfr:"\uD835\uDD21",Dfr:"\uD835\uDD07",dHar:"\u2965",dharl:"\u21C3",dharr:"\u21C2",DiacriticalAcute:"\xb4",DiacriticalDot:"\u02D9",DiacriticalDoubleAcute:"\u02DD",DiacriticalGrave:"`",DiacriticalTilde:"\u02DC",diam:"\u22C4",diamond:"\u22C4",Diamond:"\u22C4",diamondsuit:"\u2666",diams:"\u2666",die:"\xa8",DifferentialD:"\u2146",digamma:"\u03DD",disin:"\u22F2",div:"\xf7",divide:"\xf7",divideontimes:"\u22C7",divonx:"\u22C7",djcy:"\u0452",DJcy:"\u0402",dlcorn:"\u231E",dlcrop:"\u230D",dollar:"$",dopf:"\uD835\uDD55",Dopf:"\uD835\uDD3B",dot:"\u02D9",Dot:"\xa8",DotDot:"\u20DC",doteq:"\u2250",doteqdot:"\u2251",DotEqual:"\u2250",dotminus:"\u2238",dotplus:"\u2214",dotsquare:"\u22A1",doublebarwedge:"\u2306",DoubleContourIntegral:"\u222F",DoubleDot:"\xa8",DoubleDownArrow:"\u21D3",DoubleLeftArrow:"\u21D0",DoubleLeftRightArrow:"\u21D4",DoubleLeftTee:"\u2AE4",DoubleLongLeftArrow:"\u27F8",DoubleLongLeftRightArrow:"\u27FA",DoubleLongRightArrow:"\u27F9",DoubleRightArrow:"\u21D2",DoubleRightTee:"\u22A8",DoubleUpArrow:"\u21D1",DoubleUpDownArrow:"\u21D5",DoubleVerticalBar:"\u2225",downarrow:"\u2193",Downarrow:"\u21D3",DownArrow:"\u2193",DownArrowBar:"\u2913",DownArrowUpArrow:"\u21F5",DownBreve:"\u0311",downdownarrows:"\u21CA",downharpoonleft:"\u21C3",downharpoonright:"\u21C2",DownLeftRightVector:"\u2950",DownLeftTeeVector:"\u295E",DownLeftVector:"\u21BD",DownLeftVectorBar:"\u2956",DownRightTeeVector:"\u295F",DownRightVector:"\u21C1",DownRightVectorBar:"\u2957",DownTee:"\u22A4",DownTeeArrow:"\u21A7",drbkarow:"\u2910",drcorn:"\u231F",drcrop:"\u230C",dscr:"\uD835\uDCB9",Dscr:"\uD835\uDC9F",dscy:"\u0455",DScy:"\u0405",dsol:"\u29F6",dstrok:"\u0111",Dstrok:"\u0110",dtdot:"\u22F1",dtri:"\u25BF",dtrif:"\u25BE",duarr:"\u21F5",duhar:"\u296F",dwangle:"\u29A6",dzcy:"\u045F",DZcy:"\u040F",dzigrarr:"\u27FF",eacute:"\xe9",Eacute:"\xc9",easter:"\u2A6E",ecaron:"\u011B",Ecaron:"\u011A",ecir:"\u2256",ecirc:"\xea",Ecirc:"\xca",ecolon:"\u2255",ecy:"\u044D",Ecy:"\u042D",eDDot:"\u2A77",edot:"\u0117",eDot:"\u2251",Edot:"\u0116",ee:"\u2147",efDot:"\u2252",efr:"\uD835\uDD22",Efr:"\uD835\uDD08",eg:"\u2A9A",egrave:"\xe8",Egrave:"\xc8",egs:"\u2A96",egsdot:"\u2A98",el:"\u2A99",Element:"\u2208",elinters:"\u23E7",ell:"\u2113",els:"\u2A95",elsdot:"\u2A97",emacr:"\u0113",Emacr:"\u0112",empty:"\u2205",emptyset:"\u2205",EmptySmallSquare:"\u25FB",emptyv:"\u2205",EmptyVerySmallSquare:"\u25AB",emsp:"\u2003",emsp13:"\u2004",emsp14:"\u2005",eng:"\u014B",ENG:"\u014A",ensp:"\u2002",eogon:"\u0119",Eogon:"\u0118",eopf:"\uD835\uDD56",Eopf:"\uD835\uDD3C",epar:"\u22D5",eparsl:"\u29E3",eplus:"\u2A71",epsi:"\u03B5",epsilon:"\u03B5",Epsilon:"\u0395",epsiv:"\u03F5",eqcirc:"\u2256",eqcolon:"\u2255",eqsim:"\u2242",eqslantgtr:"\u2A96",eqslantless:"\u2A95",Equal:"\u2A75",equals:"=",EqualTilde:"\u2242",equest:"\u225F",Equilibrium:"\u21CC",equiv:"\u2261",equivDD:"\u2A78",eqvparsl:"\u29E5",erarr:"\u2971",erDot:"\u2253",escr:"\u212F",Escr:"\u2130",esdot:"\u2250",esim:"\u2242",Esim:"\u2A73",eta:"\u03B7",Eta:"\u0397",eth:"\xf0",ETH:"\xd0",euml:"\xeb",Euml:"\xcb",euro:"\u20AC",excl:"!",exist:"\u2203",Exists:"\u2203",expectation:"\u2130",exponentiale:"\u2147",ExponentialE:"\u2147",fallingdotseq:"\u2252",fcy:"\u0444",Fcy:"\u0424",female:"\u2640",ffilig:"\uFB03",fflig:"\uFB00",ffllig:"\uFB04",ffr:"\uD835\uDD23",Ffr:"\uD835\uDD09",filig:"\uFB01",FilledSmallSquare:"\u25FC",FilledVerySmallSquare:"\u25AA",fjlig:"fj",flat:"\u266D",fllig:"\uFB02",fltns:"\u25B1",fnof:"\u0192",fopf:"\uD835\uDD57",Fopf:"\uD835\uDD3D",forall:"\u2200",ForAll:"\u2200",fork:"\u22D4",forkv:"\u2AD9",Fouriertrf:"\u2131",fpartint:"\u2A0D",frac12:"\xbd",frac13:"\u2153",frac14:"\xbc",frac15:"\u2155",frac16:"\u2159",frac18:"\u215B",frac23:"\u2154",frac25:"\u2156",frac34:"\xbe",frac35:"\u2157",frac38:"\u215C",frac45:"\u2158",frac56:"\u215A",frac58:"\u215D",frac78:"\u215E",frasl:"\u2044",frown:"\u2322",fscr:"\uD835\uDCBB",Fscr:"\u2131",gacute:"\u01F5",gamma:"\u03B3",Gamma:"\u0393",gammad:"\u03DD",Gammad:"\u03DC",gap:"\u2A86",gbreve:"\u011F",Gbreve:"\u011E",Gcedil:"\u0122",gcirc:"\u011D",Gcirc:"\u011C",gcy:"\u0433",Gcy:"\u0413",gdot:"\u0121",Gdot:"\u0120",ge:"\u2265",gE:"\u2267",gel:"\u22DB",gEl:"\u2A8C",geq:"\u2265",geqq:"\u2267",geqslant:"\u2A7E",ges:"\u2A7E",gescc:"\u2AA9",gesdot:"\u2A80",gesdoto:"\u2A82",gesdotol:"\u2A84",gesl:"\u22DB\uFE00",gesles:"\u2A94",gfr:"\uD835\uDD24",Gfr:"\uD835\uDD0A",gg:"\u226B",Gg:"\u22D9",ggg:"\u22D9",gimel:"\u2137",gjcy:"\u0453",GJcy:"\u0403",gl:"\u2277",gla:"\u2AA5",glE:"\u2A92",glj:"\u2AA4",gnap:"\u2A8A",gnapprox:"\u2A8A",gne:"\u2A88",gnE:"\u2269",gneq:"\u2A88",gneqq:"\u2269",gnsim:"\u22E7",gopf:"\uD835\uDD58",Gopf:"\uD835\uDD3E",grave:"`",GreaterEqual:"\u2265",GreaterEqualLess:"\u22DB",GreaterFullEqual:"\u2267",GreaterGreater:"\u2AA2",GreaterLess:"\u2277",GreaterSlantEqual:"\u2A7E",GreaterTilde:"\u2273",gscr:"\u210A",Gscr:"\uD835\uDCA2",gsim:"\u2273",gsime:"\u2A8E",gsiml:"\u2A90",gt:">",Gt:"\u226B",GT:">",gtcc:"\u2AA7",gtcir:"\u2A7A",gtdot:"\u22D7",gtlPar:"\u2995",gtquest:"\u2A7C",gtrapprox:"\u2A86",gtrarr:"\u2978",gtrdot:"\u22D7",gtreqless:"\u22DB",gtreqqless:"\u2A8C",gtrless:"\u2277",gtrsim:"\u2273",gvertneqq:"\u2269\uFE00",gvnE:"\u2269\uFE00",Hacek:"\u02C7",hairsp:"\u200A",half:"\xbd",hamilt:"\u210B",hardcy:"\u044A",HARDcy:"\u042A",harr:"\u2194",hArr:"\u21D4",harrcir:"\u2948",harrw:"\u21AD",Hat:"^",hbar:"\u210F",hcirc:"\u0125",Hcirc:"\u0124",hearts:"\u2665",heartsuit:"\u2665",hellip:"\u2026",hercon:"\u22B9",hfr:"\uD835\uDD25",Hfr:"\u210C",HilbertSpace:"\u210B",hksearow:"\u2925",hkswarow:"\u2926",hoarr:"\u21FF",homtht:"\u223B",hookleftarrow:"\u21A9",hookrightarrow:"\u21AA",hopf:"\uD835\uDD59",Hopf:"\u210D",horbar:"\u2015",HorizontalLine:"\u2500",hscr:"\uD835\uDCBD",Hscr:"\u210B",hslash:"\u210F",hstrok:"\u0127",Hstrok:"\u0126",HumpDownHump:"\u224E",HumpEqual:"\u224F",hybull:"\u2043",hyphen:"\u2010",iacute:"\xed",Iacute:"\xcd",ic:"\u2063",icirc:"\xee",Icirc:"\xce",icy:"\u0438",Icy:"\u0418",Idot:"\u0130",iecy:"\u0435",IEcy:"\u0415",iexcl:"\xa1",iff:"\u21D4",ifr:"\uD835\uDD26",Ifr:"\u2111",igrave:"\xec",Igrave:"\xcc",ii:"\u2148",iiiint:"\u2A0C",iiint:"\u222D",iinfin:"\u29DC",iiota:"\u2129",ijlig:"\u0133",IJlig:"\u0132",Im:"\u2111",imacr:"\u012B",Imacr:"\u012A",image:"\u2111",ImaginaryI:"\u2148",imagline:"\u2110",imagpart:"\u2111",imath:"\u0131",imof:"\u22B7",imped:"\u01B5",Implies:"\u21D2",in:"\u2208",incare:"\u2105",infin:"\u221E",infintie:"\u29DD",inodot:"\u0131",int:"\u222B",Int:"\u222C",intcal:"\u22BA",integers:"\u2124",Integral:"\u222B",intercal:"\u22BA",Intersection:"\u22C2",intlarhk:"\u2A17",intprod:"\u2A3C",InvisibleComma:"\u2063",InvisibleTimes:"\u2062",iocy:"\u0451",IOcy:"\u0401",iogon:"\u012F",Iogon:"\u012E",iopf:"\uD835\uDD5A",Iopf:"\uD835\uDD40",iota:"\u03B9",Iota:"\u0399",iprod:"\u2A3C",iquest:"\xbf",iscr:"\uD835\uDCBE",Iscr:"\u2110",isin:"\u2208",isindot:"\u22F5",isinE:"\u22F9",isins:"\u22F4",isinsv:"\u22F3",isinv:"\u2208",it:"\u2062",itilde:"\u0129",Itilde:"\u0128",iukcy:"\u0456",Iukcy:"\u0406",iuml:"\xef",Iuml:"\xcf",jcirc:"\u0135",Jcirc:"\u0134",jcy:"\u0439",Jcy:"\u0419",jfr:"\uD835\uDD27",Jfr:"\uD835\uDD0D",jmath:"\u0237",jopf:"\uD835\uDD5B",Jopf:"\uD835\uDD41",jscr:"\uD835\uDCBF",Jscr:"\uD835\uDCA5",jsercy:"\u0458",Jsercy:"\u0408",jukcy:"\u0454",Jukcy:"\u0404",kappa:"\u03BA",Kappa:"\u039A",kappav:"\u03F0",kcedil:"\u0137",Kcedil:"\u0136",kcy:"\u043A",Kcy:"\u041A",kfr:"\uD835\uDD28",Kfr:"\uD835\uDD0E",kgreen:"\u0138",khcy:"\u0445",KHcy:"\u0425",kjcy:"\u045C",KJcy:"\u040C",kopf:"\uD835\uDD5C",Kopf:"\uD835\uDD42",kscr:"\uD835\uDCC0",Kscr:"\uD835\uDCA6",lAarr:"\u21DA",lacute:"\u013A",Lacute:"\u0139",laemptyv:"\u29B4",lagran:"\u2112",lambda:"\u03BB",Lambda:"\u039B",lang:"\u27E8",Lang:"\u27EA",langd:"\u2991",langle:"\u27E8",lap:"\u2A85",Laplacetrf:"\u2112",laquo:"\xab",larr:"\u2190",lArr:"\u21D0",Larr:"\u219E",larrb:"\u21E4",larrbfs:"\u291F",larrfs:"\u291D",larrhk:"\u21A9",larrlp:"\u21AB",larrpl:"\u2939",larrsim:"\u2973",larrtl:"\u21A2",lat:"\u2AAB",latail:"\u2919",lAtail:"\u291B",late:"\u2AAD",lates:"\u2AAD\uFE00",lbarr:"\u290C",lBarr:"\u290E",lbbrk:"\u2772",lbrace:"{",lbrack:"[",lbrke:"\u298B",lbrksld:"\u298F",lbrkslu:"\u298D",lcaron:"\u013E",Lcaron:"\u013D",lcedil:"\u013C",Lcedil:"\u013B",lceil:"\u2308",lcub:"{",lcy:"\u043B",Lcy:"\u041B",ldca:"\u2936",ldquo:"\u201C",ldquor:"\u201E",ldrdhar:"\u2967",ldrushar:"\u294B",ldsh:"\u21B2",le:"\u2264",lE:"\u2266",LeftAngleBracket:"\u27E8",leftarrow:"\u2190",Leftarrow:"\u21D0",LeftArrow:"\u2190",LeftArrowBar:"\u21E4",LeftArrowRightArrow:"\u21C6",leftarrowtail:"\u21A2",LeftCeiling:"\u2308",LeftDoubleBracket:"\u27E6",LeftDownTeeVector:"\u2961",LeftDownVector:"\u21C3",LeftDownVectorBar:"\u2959",LeftFloor:"\u230A",leftharpoondown:"\u21BD",leftharpoonup:"\u21BC",leftleftarrows:"\u21C7",leftrightarrow:"\u2194",Leftrightarrow:"\u21D4",LeftRightArrow:"\u2194",leftrightarrows:"\u21C6",leftrightharpoons:"\u21CB",leftrightsquigarrow:"\u21AD",LeftRightVector:"\u294E",LeftTee:"\u22A3",LeftTeeArrow:"\u21A4",LeftTeeVector:"\u295A",leftthreetimes:"\u22CB",LeftTriangle:"\u22B2",LeftTriangleBar:"\u29CF",LeftTriangleEqual:"\u22B4",LeftUpDownVector:"\u2951",LeftUpTeeVector:"\u2960",LeftUpVector:"\u21BF",LeftUpVectorBar:"\u2958",LeftVector:"\u21BC",LeftVectorBar:"\u2952",leg:"\u22DA",lEg:"\u2A8B",leq:"\u2264",leqq:"\u2266",leqslant:"\u2A7D",les:"\u2A7D",lescc:"\u2AA8",lesdot:"\u2A7F",lesdoto:"\u2A81",lesdotor:"\u2A83",lesg:"\u22DA\uFE00",lesges:"\u2A93",lessapprox:"\u2A85",lessdot:"\u22D6",lesseqgtr:"\u22DA",lesseqqgtr:"\u2A8B",LessEqualGreater:"\u22DA",LessFullEqual:"\u2266",LessGreater:"\u2276",lessgtr:"\u2276",LessLess:"\u2AA1",lesssim:"\u2272",LessSlantEqual:"\u2A7D",LessTilde:"\u2272",lfisht:"\u297C",lfloor:"\u230A",lfr:"\uD835\uDD29",Lfr:"\uD835\uDD0F",lg:"\u2276",lgE:"\u2A91",lHar:"\u2962",lhard:"\u21BD",lharu:"\u21BC",lharul:"\u296A",lhblk:"\u2584",ljcy:"\u0459",LJcy:"\u0409",ll:"\u226A",Ll:"\u22D8",llarr:"\u21C7",llcorner:"\u231E",Lleftarrow:"\u21DA",llhard:"\u296B",lltri:"\u25FA",lmidot:"\u0140",Lmidot:"\u013F",lmoust:"\u23B0",lmoustache:"\u23B0",lnap:"\u2A89",lnapprox:"\u2A89",lne:"\u2A87",lnE:"\u2268",lneq:"\u2A87",lneqq:"\u2268",lnsim:"\u22E6",loang:"\u27EC",loarr:"\u21FD",lobrk:"\u27E6",longleftarrow:"\u27F5",Longleftarrow:"\u27F8",LongLeftArrow:"\u27F5",longleftrightarrow:"\u27F7",Longleftrightarrow:"\u27FA",LongLeftRightArrow:"\u27F7",longmapsto:"\u27FC",longrightarrow:"\u27F6",Longrightarrow:"\u27F9",LongRightArrow:"\u27F6",looparrowleft:"\u21AB",looparrowright:"\u21AC",lopar:"\u2985",lopf:"\uD835\uDD5D",Lopf:"\uD835\uDD43",loplus:"\u2A2D",lotimes:"\u2A34",lowast:"\u2217",lowbar:"_",LowerLeftArrow:"\u2199",LowerRightArrow:"\u2198",loz:"\u25CA",lozenge:"\u25CA",lozf:"\u29EB",lpar:"(",lparlt:"\u2993",lrarr:"\u21C6",lrcorner:"\u231F",lrhar:"\u21CB",lrhard:"\u296D",lrm:"\u200E",lrtri:"\u22BF",lsaquo:"\u2039",lscr:"\uD835\uDCC1",Lscr:"\u2112",lsh:"\u21B0",Lsh:"\u21B0",lsim:"\u2272",lsime:"\u2A8D",lsimg:"\u2A8F",lsqb:"[",lsquo:"\u2018",lsquor:"\u201A",lstrok:"\u0142",Lstrok:"\u0141",lt:"<",Lt:"\u226A",LT:"<",ltcc:"\u2AA6",ltcir:"\u2A79",ltdot:"\u22D6",lthree:"\u22CB",ltimes:"\u22C9",ltlarr:"\u2976",ltquest:"\u2A7B",ltri:"\u25C3",ltrie:"\u22B4",ltrif:"\u25C2",ltrPar:"\u2996",lurdshar:"\u294A",luruhar:"\u2966",lvertneqq:"\u2268\uFE00",lvnE:"\u2268\uFE00",macr:"\xaf",male:"\u2642",malt:"\u2720",maltese:"\u2720",map:"\u21A6",Map:"\u2905",mapsto:"\u21A6",mapstodown:"\u21A7",mapstoleft:"\u21A4",mapstoup:"\u21A5",marker:"\u25AE",mcomma:"\u2A29",mcy:"\u043C",Mcy:"\u041C",mdash:"\u2014",mDDot:"\u223A",measuredangle:"\u2221",MediumSpace:"\u205F",Mellintrf:"\u2133",mfr:"\uD835\uDD2A",Mfr:"\uD835\uDD10",mho:"\u2127",micro:"\xb5",mid:"\u2223",midast:"*",midcir:"\u2AF0",middot:"\xb7",minus:"\u2212",minusb:"\u229F",minusd:"\u2238",minusdu:"\u2A2A",MinusPlus:"\u2213",mlcp:"\u2ADB",mldr:"\u2026",mnplus:"\u2213",models:"\u22A7",mopf:"\uD835\uDD5E",Mopf:"\uD835\uDD44",mp:"\u2213",mscr:"\uD835\uDCC2",Mscr:"\u2133",mstpos:"\u223E",mu:"\u03BC",Mu:"\u039C",multimap:"\u22B8",mumap:"\u22B8",nabla:"\u2207",nacute:"\u0144",Nacute:"\u0143",nang:"\u2220\u20D2",nap:"\u2249",napE:"\u2A70\u0338",napid:"\u224B\u0338",napos:"\u0149",napprox:"\u2249",natur:"\u266E",natural:"\u266E",naturals:"\u2115",nbsp:"\xa0",nbump:"\u224E\u0338",nbumpe:"\u224F\u0338",ncap:"\u2A43",ncaron:"\u0148",Ncaron:"\u0147",ncedil:"\u0146",Ncedil:"\u0145",ncong:"\u2247",ncongdot:"\u2A6D\u0338",ncup:"\u2A42",ncy:"\u043D",Ncy:"\u041D",ndash:"\u2013",ne:"\u2260",nearhk:"\u2924",nearr:"\u2197",neArr:"\u21D7",nearrow:"\u2197",nedot:"\u2250\u0338",NegativeMediumSpace:"\u200B",NegativeThickSpace:"\u200B",NegativeThinSpace:"\u200B",NegativeVeryThinSpace:"\u200B",nequiv:"\u2262",nesear:"\u2928",nesim:"\u2242\u0338",NestedGreaterGreater:"\u226B",NestedLessLess:"\u226A",NewLine:"\n",nexist:"\u2204",nexists:"\u2204",nfr:"\uD835\uDD2B",Nfr:"\uD835\uDD11",nge:"\u2271",ngE:"\u2267\u0338",ngeq:"\u2271",ngeqq:"\u2267\u0338",ngeqslant:"\u2A7E\u0338",nges:"\u2A7E\u0338",nGg:"\u22D9\u0338",ngsim:"\u2275",ngt:"\u226F",nGt:"\u226B\u20D2",ngtr:"\u226F",nGtv:"\u226B\u0338",nharr:"\u21AE",nhArr:"\u21CE",nhpar:"\u2AF2",ni:"\u220B",nis:"\u22FC",nisd:"\u22FA",niv:"\u220B",njcy:"\u045A",NJcy:"\u040A",nlarr:"\u219A",nlArr:"\u21CD",nldr:"\u2025",nle:"\u2270",nlE:"\u2266\u0338",nleftarrow:"\u219A",nLeftarrow:"\u21CD",nleftrightarrow:"\u21AE",nLeftrightarrow:"\u21CE",nleq:"\u2270",nleqq:"\u2266\u0338",nleqslant:"\u2A7D\u0338",nles:"\u2A7D\u0338",nless:"\u226E",nLl:"\u22D8\u0338",nlsim:"\u2274",nlt:"\u226E",nLt:"\u226A\u20D2",nltri:"\u22EA",nltrie:"\u22EC",nLtv:"\u226A\u0338",nmid:"\u2224",NoBreak:"\u2060",NonBreakingSpace:"\xa0",nopf:"\uD835\uDD5F",Nopf:"\u2115",not:"\xac",Not:"\u2AEC",NotCongruent:"\u2262",NotCupCap:"\u226D",NotDoubleVerticalBar:"\u2226",NotElement:"\u2209",NotEqual:"\u2260",NotEqualTilde:"\u2242\u0338",NotExists:"\u2204",NotGreater:"\u226F",NotGreaterEqual:"\u2271",NotGreaterFullEqual:"\u2267\u0338",NotGreaterGreater:"\u226B\u0338",NotGreaterLess:"\u2279",NotGreaterSlantEqual:"\u2A7E\u0338",NotGreaterTilde:"\u2275",NotHumpDownHump:"\u224E\u0338",NotHumpEqual:"\u224F\u0338",notin:"\u2209",notindot:"\u22F5\u0338",notinE:"\u22F9\u0338",notinva:"\u2209",notinvb:"\u22F7",notinvc:"\u22F6",NotLeftTriangle:"\u22EA",NotLeftTriangleBar:"\u29CF\u0338",NotLeftTriangleEqual:"\u22EC",NotLess:"\u226E",NotLessEqual:"\u2270",NotLessGreater:"\u2278",NotLessLess:"\u226A\u0338",NotLessSlantEqual:"\u2A7D\u0338",NotLessTilde:"\u2274",NotNestedGreaterGreater:"\u2AA2\u0338",NotNestedLessLess:"\u2AA1\u0338",notni:"\u220C",notniva:"\u220C",notnivb:"\u22FE",notnivc:"\u22FD",NotPrecedes:"\u2280",NotPrecedesEqual:"\u2AAF\u0338",NotPrecedesSlantEqual:"\u22E0",NotReverseElement:"\u220C",NotRightTriangle:"\u22EB",NotRightTriangleBar:"\u29D0\u0338",NotRightTriangleEqual:"\u22ED",NotSquareSubset:"\u228F\u0338",NotSquareSubsetEqual:"\u22E2",NotSquareSuperset:"\u2290\u0338",NotSquareSupersetEqual:"\u22E3",NotSubset:"\u2282\u20D2",NotSubsetEqual:"\u2288",NotSucceeds:"\u2281",NotSucceedsEqual:"\u2AB0\u0338",NotSucceedsSlantEqual:"\u22E1",NotSucceedsTilde:"\u227F\u0338",NotSuperset:"\u2283\u20D2",NotSupersetEqual:"\u2289",NotTilde:"\u2241",NotTildeEqual:"\u2244",NotTildeFullEqual:"\u2247",NotTildeTilde:"\u2249",NotVerticalBar:"\u2224",npar:"\u2226",nparallel:"\u2226",nparsl:"\u2AFD\u20E5",npart:"\u2202\u0338",npolint:"\u2A14",npr:"\u2280",nprcue:"\u22E0",npre:"\u2AAF\u0338",nprec:"\u2280",npreceq:"\u2AAF\u0338",nrarr:"\u219B",nrArr:"\u21CF",nrarrc:"\u2933\u0338",nrarrw:"\u219D\u0338",nrightarrow:"\u219B",nRightarrow:"\u21CF",nrtri:"\u22EB",nrtrie:"\u22ED",nsc:"\u2281",nsccue:"\u22E1",nsce:"\u2AB0\u0338",nscr:"\uD835\uDCC3",Nscr:"\uD835\uDCA9",nshortmid:"\u2224",nshortparallel:"\u2226",nsim:"\u2241",nsime:"\u2244",nsimeq:"\u2244",nsmid:"\u2224",nspar:"\u2226",nsqsube:"\u22E2",nsqsupe:"\u22E3",nsub:"\u2284",nsube:"\u2288",nsubE:"\u2AC5\u0338",nsubset:"\u2282\u20D2",nsubseteq:"\u2288",nsubseteqq:"\u2AC5\u0338",nsucc:"\u2281",nsucceq:"\u2AB0\u0338",nsup:"\u2285",nsupe:"\u2289",nsupE:"\u2AC6\u0338",nsupset:"\u2283\u20D2",nsupseteq:"\u2289",nsupseteqq:"\u2AC6\u0338",ntgl:"\u2279",ntilde:"\xf1",Ntilde:"\xd1",ntlg:"\u2278",ntriangleleft:"\u22EA",ntrianglelefteq:"\u22EC",ntriangleright:"\u22EB",ntrianglerighteq:"\u22ED",nu:"\u03BD",Nu:"\u039D",num:"#",numero:"\u2116",numsp:"\u2007",nvap:"\u224D\u20D2",nvdash:"\u22AC",nvDash:"\u22AD",nVdash:"\u22AE",nVDash:"\u22AF",nvge:"\u2265\u20D2",nvgt:">\u20D2",nvHarr:"\u2904",nvinfin:"\u29DE",nvlArr:"\u2902",nvle:"\u2264\u20D2",nvlt:"<\u20D2",nvltrie:"\u22B4\u20D2",nvrArr:"\u2903",nvrtrie:"\u22B5\u20D2",nvsim:"\u223C\u20D2",nwarhk:"\u2923",nwarr:"\u2196",nwArr:"\u21D6",nwarrow:"\u2196",nwnear:"\u2927",oacute:"\xf3",Oacute:"\xd3",oast:"\u229B",ocir:"\u229A",ocirc:"\xf4",Ocirc:"\xd4",ocy:"\u043E",Ocy:"\u041E",odash:"\u229D",odblac:"\u0151",Odblac:"\u0150",odiv:"\u2A38",odot:"\u2299",odsold:"\u29BC",oelig:"\u0153",OElig:"\u0152",ofcir:"\u29BF",ofr:"\uD835\uDD2C",Ofr:"\uD835\uDD12",ogon:"\u02DB",ograve:"\xf2",Ograve:"\xd2",ogt:"\u29C1",ohbar:"\u29B5",ohm:"\u03A9",oint:"\u222E",olarr:"\u21BA",olcir:"\u29BE",olcross:"\u29BB",oline:"\u203E",olt:"\u29C0",omacr:"\u014D",Omacr:"\u014C",omega:"\u03C9",Omega:"\u03A9",omicron:"\u03BF",Omicron:"\u039F",omid:"\u29B6",ominus:"\u2296",oopf:"\uD835\uDD60",Oopf:"\uD835\uDD46",opar:"\u29B7",OpenCurlyDoubleQuote:"\u201C",OpenCurlyQuote:"\u2018",operp:"\u29B9",oplus:"\u2295",or:"\u2228",Or:"\u2A54",orarr:"\u21BB",ord:"\u2A5D",order:"\u2134",orderof:"\u2134",ordf:"\xaa",ordm:"\xba",origof:"\u22B6",oror:"\u2A56",orslope:"\u2A57",orv:"\u2A5B",oS:"\u24C8",oscr:"\u2134",Oscr:"\uD835\uDCAA",oslash:"\xf8",Oslash:"\xd8",osol:"\u2298",otilde:"\xf5",Otilde:"\xd5",otimes:"\u2297",Otimes:"\u2A37",otimesas:"\u2A36",ouml:"\xf6",Ouml:"\xd6",ovbar:"\u233D",OverBar:"\u203E",OverBrace:"\u23DE",OverBracket:"\u23B4",OverParenthesis:"\u23DC",par:"\u2225",para:"\xb6",parallel:"\u2225",parsim:"\u2AF3",parsl:"\u2AFD",part:"\u2202",PartialD:"\u2202",pcy:"\u043F",Pcy:"\u041F",percnt:"%",period:".",permil:"\u2030",perp:"\u22A5",pertenk:"\u2031",pfr:"\uD835\uDD2D",Pfr:"\uD835\uDD13",phi:"\u03C6",Phi:"\u03A6",phiv:"\u03D5",phmmat:"\u2133",phone:"\u260E",pi:"\u03C0",Pi:"\u03A0",pitchfork:"\u22D4",piv:"\u03D6",planck:"\u210F",planckh:"\u210E",plankv:"\u210F",plus:"+",plusacir:"\u2A23",plusb:"\u229E",pluscir:"\u2A22",plusdo:"\u2214",plusdu:"\u2A25",pluse:"\u2A72",PlusMinus:"\xb1",plusmn:"\xb1",plussim:"\u2A26",plustwo:"\u2A27",pm:"\xb1",Poincareplane:"\u210C",pointint:"\u2A15",popf:"\uD835\uDD61",Popf:"\u2119",pound:"\xa3",pr:"\u227A",Pr:"\u2ABB",prap:"\u2AB7",prcue:"\u227C",pre:"\u2AAF",prE:"\u2AB3",prec:"\u227A",precapprox:"\u2AB7",preccurlyeq:"\u227C",Precedes:"\u227A",PrecedesEqual:"\u2AAF",PrecedesSlantEqual:"\u227C",PrecedesTilde:"\u227E",preceq:"\u2AAF",precnapprox:"\u2AB9",precneqq:"\u2AB5",precnsim:"\u22E8",precsim:"\u227E",prime:"\u2032",Prime:"\u2033",primes:"\u2119",prnap:"\u2AB9",prnE:"\u2AB5",prnsim:"\u22E8",prod:"\u220F",Product:"\u220F",profalar:"\u232E",profline:"\u2312",profsurf:"\u2313",prop:"\u221D",Proportion:"\u2237",Proportional:"\u221D",propto:"\u221D",prsim:"\u227E",prurel:"\u22B0",pscr:"\uD835\uDCC5",Pscr:"\uD835\uDCAB",psi:"\u03C8",Psi:"\u03A8",puncsp:"\u2008",qfr:"\uD835\uDD2E",Qfr:"\uD835\uDD14",qint:"\u2A0C",qopf:"\uD835\uDD62",Qopf:"\u211A",qprime:"\u2057",qscr:"\uD835\uDCC6",Qscr:"\uD835\uDCAC",quaternions:"\u210D",quatint:"\u2A16",quest:"?",questeq:"\u225F",quot:'"',QUOT:'"',rAarr:"\u21DB",race:"\u223D\u0331",racute:"\u0155",Racute:"\u0154",radic:"\u221A",raemptyv:"\u29B3",rang:"\u27E9",Rang:"\u27EB",rangd:"\u2992",range:"\u29A5",rangle:"\u27E9",raquo:"\xbb",rarr:"\u2192",rArr:"\u21D2",Rarr:"\u21A0",rarrap:"\u2975",rarrb:"\u21E5",rarrbfs:"\u2920",rarrc:"\u2933",rarrfs:"\u291E",rarrhk:"\u21AA",rarrlp:"\u21AC",rarrpl:"\u2945",rarrsim:"\u2974",rarrtl:"\u21A3",Rarrtl:"\u2916",rarrw:"\u219D",ratail:"\u291A",rAtail:"\u291C",ratio:"\u2236",rationals:"\u211A",rbarr:"\u290D",rBarr:"\u290F",RBarr:"\u2910",rbbrk:"\u2773",rbrace:"}",rbrack:"]",rbrke:"\u298C",rbrksld:"\u298E",rbrkslu:"\u2990",rcaron:"\u0159",Rcaron:"\u0158",rcedil:"\u0157",Rcedil:"\u0156",rceil:"\u2309",rcub:"}",rcy:"\u0440",Rcy:"\u0420",rdca:"\u2937",rdldhar:"\u2969",rdquo:"\u201D",rdquor:"\u201D",rdsh:"\u21B3",Re:"\u211C",real:"\u211C",realine:"\u211B",realpart:"\u211C",reals:"\u211D",rect:"\u25AD",reg:"\xae",REG:"\xae",ReverseElement:"\u220B",ReverseEquilibrium:"\u21CB",ReverseUpEquilibrium:"\u296F",rfisht:"\u297D",rfloor:"\u230B",rfr:"\uD835\uDD2F",Rfr:"\u211C",rHar:"\u2964",rhard:"\u21C1",rharu:"\u21C0",rharul:"\u296C",rho:"\u03C1",Rho:"\u03A1",rhov:"\u03F1",RightAngleBracket:"\u27E9",rightarrow:"\u2192",Rightarrow:"\u21D2",RightArrow:"\u2192",RightArrowBar:"\u21E5",RightArrowLeftArrow:"\u21C4",rightarrowtail:"\u21A3",RightCeiling:"\u2309",RightDoubleBracket:"\u27E7",RightDownTeeVector:"\u295D",RightDownVector:"\u21C2",RightDownVectorBar:"\u2955",RightFloor:"\u230B",rightharpoondown:"\u21C1",rightharpoonup:"\u21C0",rightleftarrows:"\u21C4",rightleftharpoons:"\u21CC",rightrightarrows:"\u21C9",rightsquigarrow:"\u219D",RightTee:"\u22A2",RightTeeArrow:"\u21A6",RightTeeVector:"\u295B",rightthreetimes:"\u22CC",RightTriangle:"\u22B3",RightTriangleBar:"\u29D0",RightTriangleEqual:"\u22B5",RightUpDownVector:"\u294F",RightUpTeeVector:"\u295C",RightUpVector:"\u21BE",RightUpVectorBar:"\u2954",RightVector:"\u21C0",RightVectorBar:"\u2953",ring:"\u02DA",risingdotseq:"\u2253",rlarr:"\u21C4",rlhar:"\u21CC",rlm:"\u200F",rmoust:"\u23B1",rmoustache:"\u23B1",rnmid:"\u2AEE",roang:"\u27ED",roarr:"\u21FE",robrk:"\u27E7",ropar:"\u2986",ropf:"\uD835\uDD63",Ropf:"\u211D",roplus:"\u2A2E",rotimes:"\u2A35",RoundImplies:"\u2970",rpar:")",rpargt:"\u2994",rppolint:"\u2A12",rrarr:"\u21C9",Rrightarrow:"\u21DB",rsaquo:"\u203A",rscr:"\uD835\uDCC7",Rscr:"\u211B",rsh:"\u21B1",Rsh:"\u21B1",rsqb:"]",rsquo:"\u2019",rsquor:"\u2019",rthree:"\u22CC",rtimes:"\u22CA",rtri:"\u25B9",rtrie:"\u22B5",rtrif:"\u25B8",rtriltri:"\u29CE",RuleDelayed:"\u29F4",ruluhar:"\u2968",rx:"\u211E",sacute:"\u015B",Sacute:"\u015A",sbquo:"\u201A",sc:"\u227B",Sc:"\u2ABC",scap:"\u2AB8",scaron:"\u0161",Scaron:"\u0160",sccue:"\u227D",sce:"\u2AB0",scE:"\u2AB4",scedil:"\u015F",Scedil:"\u015E",scirc:"\u015D",Scirc:"\u015C",scnap:"\u2ABA",scnE:"\u2AB6",scnsim:"\u22E9",scpolint:"\u2A13",scsim:"\u227F",scy:"\u0441",Scy:"\u0421",sdot:"\u22C5",sdotb:"\u22A1",sdote:"\u2A66",searhk:"\u2925",searr:"\u2198",seArr:"\u21D8",searrow:"\u2198",sect:"\xa7",semi:";",seswar:"\u2929",setminus:"\u2216",setmn:"\u2216",sext:"\u2736",sfr:"\uD835\uDD30",Sfr:"\uD835\uDD16",sfrown:"\u2322",sharp:"\u266F",shchcy:"\u0449",SHCHcy:"\u0429",shcy:"\u0448",SHcy:"\u0428",ShortDownArrow:"\u2193",ShortLeftArrow:"\u2190",shortmid:"\u2223",shortparallel:"\u2225",ShortRightArrow:"\u2192",ShortUpArrow:"\u2191",shy:"\xad",sigma:"\u03C3",Sigma:"\u03A3",sigmaf:"\u03C2",sigmav:"\u03C2",sim:"\u223C",simdot:"\u2A6A",sime:"\u2243",simeq:"\u2243",simg:"\u2A9E",simgE:"\u2AA0",siml:"\u2A9D",simlE:"\u2A9F",simne:"\u2246",simplus:"\u2A24",simrarr:"\u2972",slarr:"\u2190",SmallCircle:"\u2218",smallsetminus:"\u2216",smashp:"\u2A33",smeparsl:"\u29E4",smid:"\u2223",smile:"\u2323",smt:"\u2AAA",smte:"\u2AAC",smtes:"\u2AAC\uFE00",softcy:"\u044C",SOFTcy:"\u042C",sol:"/",solb:"\u29C4",solbar:"\u233F",sopf:"\uD835\uDD64",Sopf:"\uD835\uDD4A",spades:"\u2660",spadesuit:"\u2660",spar:"\u2225",sqcap:"\u2293",sqcaps:"\u2293\uFE00",sqcup:"\u2294",sqcups:"\u2294\uFE00",Sqrt:"\u221A",sqsub:"\u228F",sqsube:"\u2291",sqsubset:"\u228F",sqsubseteq:"\u2291",sqsup:"\u2290",sqsupe:"\u2292",sqsupset:"\u2290",sqsupseteq:"\u2292",squ:"\u25A1",square:"\u25A1",Square:"\u25A1",SquareIntersection:"\u2293",SquareSubset:"\u228F",SquareSubsetEqual:"\u2291",SquareSuperset:"\u2290",SquareSupersetEqual:"\u2292",SquareUnion:"\u2294",squarf:"\u25AA",squf:"\u25AA",srarr:"\u2192",sscr:"\uD835\uDCC8",Sscr:"\uD835\uDCAE",ssetmn:"\u2216",ssmile:"\u2323",sstarf:"\u22C6",star:"\u2606",Star:"\u22C6",starf:"\u2605",straightepsilon:"\u03F5",straightphi:"\u03D5",strns:"\xaf",sub:"\u2282",Sub:"\u22D0",subdot:"\u2ABD",sube:"\u2286",subE:"\u2AC5",subedot:"\u2AC3",submult:"\u2AC1",subne:"\u228A",subnE:"\u2ACB",subplus:"\u2ABF",subrarr:"\u2979",subset:"\u2282",Subset:"\u22D0",subseteq:"\u2286",subseteqq:"\u2AC5",SubsetEqual:"\u2286",subsetneq:"\u228A",subsetneqq:"\u2ACB",subsim:"\u2AC7",subsub:"\u2AD5",subsup:"\u2AD3",succ:"\u227B",succapprox:"\u2AB8",succcurlyeq:"\u227D",Succeeds:"\u227B",SucceedsEqual:"\u2AB0",SucceedsSlantEqual:"\u227D",SucceedsTilde:"\u227F",succeq:"\u2AB0",succnapprox:"\u2ABA",succneqq:"\u2AB6",succnsim:"\u22E9",succsim:"\u227F",SuchThat:"\u220B",sum:"\u2211",Sum:"\u2211",sung:"\u266A",sup:"\u2283",Sup:"\u22D1",sup1:"\xb9",sup2:"\xb2",sup3:"\xb3",supdot:"\u2ABE",supdsub:"\u2AD8",supe:"\u2287",supE:"\u2AC6",supedot:"\u2AC4",Superset:"\u2283",SupersetEqual:"\u2287",suphsol:"\u27C9",suphsub:"\u2AD7",suplarr:"\u297B",supmult:"\u2AC2",supne:"\u228B",supnE:"\u2ACC",supplus:"\u2AC0",supset:"\u2283",Supset:"\u22D1",supseteq:"\u2287",supseteqq:"\u2AC6",supsetneq:"\u228B",supsetneqq:"\u2ACC",supsim:"\u2AC8",supsub:"\u2AD4",supsup:"\u2AD6",swarhk:"\u2926",swarr:"\u2199",swArr:"\u21D9",swarrow:"\u2199",swnwar:"\u292A",szlig:"\xdf",Tab:"	",target:"\u2316",tau:"\u03C4",Tau:"\u03A4",tbrk:"\u23B4",tcaron:"\u0165",Tcaron:"\u0164",tcedil:"\u0163",Tcedil:"\u0162",tcy:"\u0442",Tcy:"\u0422",tdot:"\u20DB",telrec:"\u2315",tfr:"\uD835\uDD31",Tfr:"\uD835\uDD17",there4:"\u2234",therefore:"\u2234",Therefore:"\u2234",theta:"\u03B8",Theta:"\u0398",thetasym:"\u03D1",thetav:"\u03D1",thickapprox:"\u2248",thicksim:"\u223C",ThickSpace:"\u205F\u200A",thinsp:"\u2009",ThinSpace:"\u2009",thkap:"\u2248",thksim:"\u223C",thorn:"\xfe",THORN:"\xde",tilde:"\u02DC",Tilde:"\u223C",TildeEqual:"\u2243",TildeFullEqual:"\u2245",TildeTilde:"\u2248",times:"\xd7",timesb:"\u22A0",timesbar:"\u2A31",timesd:"\u2A30",tint:"\u222D",toea:"\u2928",top:"\u22A4",topbot:"\u2336",topcir:"\u2AF1",topf:"\uD835\uDD65",Topf:"\uD835\uDD4B",topfork:"\u2ADA",tosa:"\u2929",tprime:"\u2034",trade:"\u2122",TRADE:"\u2122",triangle:"\u25B5",triangledown:"\u25BF",triangleleft:"\u25C3",trianglelefteq:"\u22B4",triangleq:"\u225C",triangleright:"\u25B9",trianglerighteq:"\u22B5",tridot:"\u25EC",trie:"\u225C",triminus:"\u2A3A",TripleDot:"\u20DB",triplus:"\u2A39",trisb:"\u29CD",tritime:"\u2A3B",trpezium:"\u23E2",tscr:"\uD835\uDCC9",Tscr:"\uD835\uDCAF",tscy:"\u0446",TScy:"\u0426",tshcy:"\u045B",TSHcy:"\u040B",tstrok:"\u0167",Tstrok:"\u0166",twixt:"\u226C",twoheadleftarrow:"\u219E",twoheadrightarrow:"\u21A0",uacute:"\xfa",Uacute:"\xda",uarr:"\u2191",uArr:"\u21D1",Uarr:"\u219F",Uarrocir:"\u2949",ubrcy:"\u045E",Ubrcy:"\u040E",ubreve:"\u016D",Ubreve:"\u016C",ucirc:"\xfb",Ucirc:"\xdb",ucy:"\u0443",Ucy:"\u0423",udarr:"\u21C5",udblac:"\u0171",Udblac:"\u0170",udhar:"\u296E",ufisht:"\u297E",ufr:"\uD835\uDD32",Ufr:"\uD835\uDD18",ugrave:"\xf9",Ugrave:"\xd9",uHar:"\u2963",uharl:"\u21BF",uharr:"\u21BE",uhblk:"\u2580",ulcorn:"\u231C",ulcorner:"\u231C",ulcrop:"\u230F",ultri:"\u25F8",umacr:"\u016B",Umacr:"\u016A",uml:"\xa8",UnderBar:"_",UnderBrace:"\u23DF",UnderBracket:"\u23B5",UnderParenthesis:"\u23DD",Union:"\u22C3",UnionPlus:"\u228E",uogon:"\u0173",Uogon:"\u0172",uopf:"\uD835\uDD66",Uopf:"\uD835\uDD4C",uparrow:"\u2191",Uparrow:"\u21D1",UpArrow:"\u2191",UpArrowBar:"\u2912",UpArrowDownArrow:"\u21C5",updownarrow:"\u2195",Updownarrow:"\u21D5",UpDownArrow:"\u2195",UpEquilibrium:"\u296E",upharpoonleft:"\u21BF",upharpoonright:"\u21BE",uplus:"\u228E",UpperLeftArrow:"\u2196",UpperRightArrow:"\u2197",upsi:"\u03C5",Upsi:"\u03D2",upsih:"\u03D2",upsilon:"\u03C5",Upsilon:"\u03A5",UpTee:"\u22A5",UpTeeArrow:"\u21A5",upuparrows:"\u21C8",urcorn:"\u231D",urcorner:"\u231D",urcrop:"\u230E",uring:"\u016F",Uring:"\u016E",urtri:"\u25F9",uscr:"\uD835\uDCCA",Uscr:"\uD835\uDCB0",utdot:"\u22F0",utilde:"\u0169",Utilde:"\u0168",utri:"\u25B5",utrif:"\u25B4",uuarr:"\u21C8",uuml:"\xfc",Uuml:"\xdc",uwangle:"\u29A7",vangrt:"\u299C",varepsilon:"\u03F5",varkappa:"\u03F0",varnothing:"\u2205",varphi:"\u03D5",varpi:"\u03D6",varpropto:"\u221D",varr:"\u2195",vArr:"\u21D5",varrho:"\u03F1",varsigma:"\u03C2",varsubsetneq:"\u228A\uFE00",varsubsetneqq:"\u2ACB\uFE00",varsupsetneq:"\u228B\uFE00",varsupsetneqq:"\u2ACC\uFE00",vartheta:"\u03D1",vartriangleleft:"\u22B2",vartriangleright:"\u22B3",vBar:"\u2AE8",Vbar:"\u2AEB",vBarv:"\u2AE9",vcy:"\u0432",Vcy:"\u0412",vdash:"\u22A2",vDash:"\u22A8",Vdash:"\u22A9",VDash:"\u22AB",Vdashl:"\u2AE6",vee:"\u2228",Vee:"\u22C1",veebar:"\u22BB",veeeq:"\u225A",vellip:"\u22EE",verbar:"|",Verbar:"\u2016",vert:"|",Vert:"\u2016",VerticalBar:"\u2223",VerticalLine:"|",VerticalSeparator:"\u2758",VerticalTilde:"\u2240",VeryThinSpace:"\u200A",vfr:"\uD835\uDD33",Vfr:"\uD835\uDD19",vltri:"\u22B2",vnsub:"\u2282\u20D2",vnsup:"\u2283\u20D2",vopf:"\uD835\uDD67",Vopf:"\uD835\uDD4D",vprop:"\u221D",vrtri:"\u22B3",vscr:"\uD835\uDCCB",Vscr:"\uD835\uDCB1",vsubne:"\u228A\uFE00",vsubnE:"\u2ACB\uFE00",vsupne:"\u228B\uFE00",vsupnE:"\u2ACC\uFE00",Vvdash:"\u22AA",vzigzag:"\u299A",wcirc:"\u0175",Wcirc:"\u0174",wedbar:"\u2A5F",wedge:"\u2227",Wedge:"\u22C0",wedgeq:"\u2259",weierp:"\u2118",wfr:"\uD835\uDD34",Wfr:"\uD835\uDD1A",wopf:"\uD835\uDD68",Wopf:"\uD835\uDD4E",wp:"\u2118",wr:"\u2240",wreath:"\u2240",wscr:"\uD835\uDCCC",Wscr:"\uD835\uDCB2",xcap:"\u22C2",xcirc:"\u25EF",xcup:"\u22C3",xdtri:"\u25BD",xfr:"\uD835\uDD35",Xfr:"\uD835\uDD1B",xharr:"\u27F7",xhArr:"\u27FA",xi:"\u03BE",Xi:"\u039E",xlarr:"\u27F5",xlArr:"\u27F8",xmap:"\u27FC",xnis:"\u22FB",xodot:"\u2A00",xopf:"\uD835\uDD69",Xopf:"\uD835\uDD4F",xoplus:"\u2A01",xotime:"\u2A02",xrarr:"\u27F6",xrArr:"\u27F9",xscr:"\uD835\uDCCD",Xscr:"\uD835\uDCB3",xsqcup:"\u2A06",xuplus:"\u2A04",xutri:"\u25B3",xvee:"\u22C1",xwedge:"\u22C0",yacute:"\xfd",Yacute:"\xdd",yacy:"\u044F",YAcy:"\u042F",ycirc:"\u0177",Ycirc:"\u0176",ycy:"\u044B",Ycy:"\u042B",yen:"\xa5",yfr:"\uD835\uDD36",Yfr:"\uD835\uDD1C",yicy:"\u0457",YIcy:"\u0407",yopf:"\uD835\uDD6A",Yopf:"\uD835\uDD50",yscr:"\uD835\uDCCE",Yscr:"\uD835\uDCB4",yucy:"\u044E",YUcy:"\u042E",yuml:"\xff",Yuml:"\u0178",zacute:"\u017A",Zacute:"\u0179",zcaron:"\u017E",Zcaron:"\u017D",zcy:"\u0437",Zcy:"\u0417",zdot:"\u017C",Zdot:"\u017B",zeetrf:"\u2128",ZeroWidthSpace:"\u200B",zeta:"\u03B6",Zeta:"\u0396",zfr:"\uD835\uDD37",Zfr:"\u2128",zhcy:"\u0436",ZHcy:"\u0416",zigrarr:"\u21DD",zopf:"\uD835\uDD6B",Zopf:"\u2124",zscr:"\uD835\uDCCF",Zscr:"\uD835\uDCB5",zwj:"\u200D",zwnj:"\u200C"},l={aacute:"\xe1",Aacute:"\xc1",acirc:"\xe2",Acirc:"\xc2",acute:"\xb4",aelig:"\xe6",AElig:"\xc6",agrave:"\xe0",Agrave:"\xc0",amp:"&",AMP:"&",aring:"\xe5",Aring:"\xc5",atilde:"\xe3",Atilde:"\xc3",auml:"\xe4",Auml:"\xc4",brvbar:"\xa6",ccedil:"\xe7",Ccedil:"\xc7",cedil:"\xb8",cent:"\xa2",copy:"\xa9",COPY:"\xa9",curren:"\xa4",deg:"\xb0",divide:"\xf7",eacute:"\xe9",Eacute:"\xc9",ecirc:"\xea",Ecirc:"\xca",egrave:"\xe8",Egrave:"\xc8",eth:"\xf0",ETH:"\xd0",euml:"\xeb",Euml:"\xcb",frac12:"\xbd",frac14:"\xbc",frac34:"\xbe",gt:">",GT:">",iacute:"\xed",Iacute:"\xcd",icirc:"\xee",Icirc:"\xce",iexcl:"\xa1",igrave:"\xec",Igrave:"\xcc",iquest:"\xbf",iuml:"\xef",Iuml:"\xcf",laquo:"\xab",lt:"<",LT:"<",macr:"\xaf",micro:"\xb5",middot:"\xb7",nbsp:"\xa0",not:"\xac",ntilde:"\xf1",Ntilde:"\xd1",oacute:"\xf3",Oacute:"\xd3",ocirc:"\xf4",Ocirc:"\xd4",ograve:"\xf2",Ograve:"\xd2",ordf:"\xaa",ordm:"\xba",oslash:"\xf8",Oslash:"\xd8",otilde:"\xf5",Otilde:"\xd5",ouml:"\xf6",Ouml:"\xd6",para:"\xb6",plusmn:"\xb1",pound:"\xa3",quot:'"',QUOT:'"',raquo:"\xbb",reg:"\xae",REG:"\xae",sect:"\xa7",shy:"\xad",sup1:"\xb9",sup2:"\xb2",sup3:"\xb3",szlig:"\xdf",thorn:"\xfe",THORN:"\xde",times:"\xd7",uacute:"\xfa",Uacute:"\xda",ucirc:"\xfb",Ucirc:"\xdb",ugrave:"\xf9",Ugrave:"\xd9",uml:"\xa8",uuml:"\xfc",Uuml:"\xdc",yacute:"\xfd",Yacute:"\xdd",yen:"\xa5",yuml:"\xff"},m={"0":"\uFFFD","128":"\u20AC","130":"\u201A","131":"\u0192","132":"\u201E","133":"\u2026","134":"\u2020","135":"\u2021","136":"\u02C6","137":"\u2030","138":"\u0160","139":"\u2039","140":"\u0152","142":"\u017D","145":"\u2018","146":"\u2019","147":"\u201C","148":"\u201D","149":"\u2022","150":"\u2013","151":"\u2014","152":"\u02DC","153":"\u2122","154":"\u0161","155":"\u203A","156":"\u0153","158":"\u017E","159":"\u0178"},n=[1,2,3,4,5,6,7,8,11,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,155,156,157,158,159,64976,64977,64978,64979,64980,64981,64982,64983,64984,64985,64986,64987,64988,64989,64990,64991,64992,64993,64994,64995,64996,64997,64998,64999,65e3,65001,65002,65003,65004,65005,65006,65007,65534,65535,131070,131071,196606,196607,262142,262143,327678,327679,393214,393215,458750,458751,524286,524287,589822,589823,655358,655359,720894,720895,786430,786431,851966,851967,917502,917503,983038,983039,1048574,1048575,1114110,1114111],o=String.fromCharCode,p={}.hasOwnProperty,h=function(a,b){return p.call(a,b)},q=function(a,c){for(var b=-1,d=a.length;++b<d;)if(a[b]==c)return!0;return!1},r=function(b,c){if(!b)return c;var a,d={};for(a in c)d[a]=h(b,a)?b[a]:c[a];return d},s=function(a,b){var c="";return a>=55296&&a<=57343||a>1114111?(b&&t("character reference outside the permissible Unicode range"),"\uFFFD"):h(m,a)?(b&&t("disallowed character reference"),m[a]):(b&&q(n,a)&&t("disallowed character reference"),a>65535&&(a-=65536,c+=o(a>>>10&1023|55296),a=56320|1023&a),c+=o(a))},t=function(a){throw Error("Parse error: "+a)},g=function(a,b){var c=(b=r(b,g.options)).strict;return c&&i.test(a)&&t("malformed character reference"),a.replace(j,function(g,h,i,p,j,q,m,r,u){var a,d,n,o,e,f;return h?k[e=h]:i?(e=i,(f=p)&&b.isAttributeValue)?(c&&"="==f&&t("`&` did not start a character reference"),g):(c&&t("named character reference was not terminated by a semicolon"),l[e]+(f||"")):j?(n=j,d=q,c&&!d&&t("character reference was not terminated by a semicolon"),a=parseInt(n,10),s(a,c)):m?(o=m,d=r,c&&!d&&t("character reference was not terminated by a semicolon"),a=parseInt(o,16),s(a,c)):(c&&t("named character reference was not terminated by a semicolon"),g)})};g.options={isAttributeValue:!1,strict:!1};var b={version:"1.2.0",decode:g};if("function"==typeof define&&"object"==typeof define.amd&&define.amd)define(function(){return b});else if(c&&!c.nodeType){if(f)f.exports=b;else for(var d in b)h(b,d)&&(c[d]=b[d])}else e.he=b}
Decode(document);
					
/* render v1.1 */

(function ($)
{
	Render = function()
	{
		var idIndex = 0;
		
        var render = function($element, _data)
		{
            var data = _data == undefined ? { $root: $element } : _data;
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
						
                        itemData[command[0]] = context.jquery ? $(context[key]) : context[key];
						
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
				
				if ($element.attr('render-template') != undefined)
				{
				    callTemplate($element, $element.attr('render-template'), data);
				    return;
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
		
		var callTemplate = function($element, name, data)
		{
		    //data.$e = $element;
		    
			var variables = '';
			
			for (key in data)
				variables += 'var {0} = {1}; '.format(key, 'this.' + key);
			
			var _data = undefined;
			
			if ($element.hasAttr('render-data'))
			{
    			try
    			{
    				_data = new Function('{0}; return \{{1}\};'.format(variables, $element.attr('render-data'))).call(data);
    			}
    			catch(ex)
    			{
    				console.error(ex);
    				console.log('{0}; return \{{1}\};'.format(variables, $element.attr('render-data')));
    				console.log(data);
    				console.log('Template render error');
    			}
			}
			
			for (key in data)
    		    if (_data[key] == undefined)
    		        _data[key] = data[key];
			
			var $template = $('#' + name);
		    
		    $element.html($template.html());
		    $element.data('bind:context', _data);
		    
		    $element.find('> *').each(function()
            {
                bind($(this), _data);
            });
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
            render: function($element, data)
            {
                render($element, data);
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

/* extends v1.1 */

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

/* TSK */

(function($) {
	TSK = function()
	{
		var $xml = null;
		var isIE11 = !!window.MSInputMethodContext && !!document.documentMode;
		var isFirefox = navigator.userAgent.toLowerCase().indexOf('firefox') > -1;
		var $sections = null;
		$ClinicalDocument = null;
		
		function render()
		{
			initXml();
			
			TSK.$ClinicalDocument = $xml.findBy('ClinicalDocument');
			TSK.$sections = TSK.$ClinicalDocument.findBy('component/structuredBody/component/section');
			TSK.$patientRole = TSK.$ClinicalDocument.findBy('recordTarget/patientRole');
			
			Header.render();
			Diagnoses.render();
			Researches.render();
			Operations.render();
			Drugs.render();
			Devices.render();
			Analyses.render();
			Immunisations.render();
			StationaryEpicrises.render();
			AmbulanceEpicrises.render();
			AmbulanceCards.render();
			ReservationsReferrals.render();
			Metrics.render();
			Risks.render();
			Disability.render();
			Doctors.render();
			Menu.render();
			
			$('#whole-Page-Wrapper').show();
			actions();
		}
		
		function initXml()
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
		
		function actions()
		{			
        	$('#show-all-hidden-link').on('click', function()
        	{
        	    var $t = $(this);
        	    var $b = $t.find('b');
        	    
        		if ($b.text() == 'Näita kõiki andmeid') $('.sub-data-block').show(); else $('.sub-data-block').hide();
        		if ($b.text() == 'Näita kõiki andmeid') $('.sub-data-block').closest('.data-block').find('.show-hidden-link b').text('Peida andmed'); else $('.sub-data-block').closest('.data-block').find('.show-hidden-link b').text('Näita andmeid');
        		if ($b.text() == 'Näita kõiki andmeid') $b.text('Peida kõik andmed'); else $b.text('Näita kõiki andmeid'); 
        	});
        	
        	$('body').one('click', '.analyse-table-link', function() {
        	     Render.render($('#LaboratoorsedUuringud-block'));
        	});
	
        	$('body').on('click', '.show-hidden-link', function()
        	{
        	     var $t = $(this);
        	     var $b = $t.find('.toggle-link');
        	     var $data = $t.closest('.data-block').find('.sub-data-block');
        	     
        	     if ($data.is(':visible')) { 
        	     	$data.hide();
        	     } else {
        	     	$data.show();
        	     }
        	     if ($data.is(':visible')) { 
        	     	$b.text('Peida andmed'); 
        	     } else {
        	     	$b.text('Näita andmeid'); 
        	     }
        	});
        	
        	$('.show-hidden-link').click();
        	$('#Diagnoosid-block, #Uuringud-block, #Operatsioonid-block, #Ravimid-block').find('.show-hidden-link').click();
        	
        	$('body').on('click', '.print-checkbox', function()
        	{
        	    var $t = $(this);
        	    var opt = $t.attr('id').split('-')[1];
        	    
        	    if (opt == 'all')
            	{
            		if ($('#print-' + opt).is(':checked'))
            		{
            			$('.print-checkbox').attr('checked', true);
            			$('#print-version-all').addClass('show-version');
            			$('#print-version-part').removeClass('show-version');
            			$('.data-block').removeClass('hide-block-in-print');
            			$('.print-toggle').removeClass('hide-block-in-print');
            		}
            		else
            		{
            			$('.print-checkbox').attr('checked', false);
            			$('#print-version-all').removeClass('show-version');
            			$('#print-version-part').addClass('show-version');
            			//$('.data-block').addClass('hide-block-in-print');
            			$('.print-toggle').addClass('hide-block-in-print');
            		}
            	}
            	else
            	{
            		$('#print-all').attr ('checked', false );
            		//$('.print-toggle').addClass('hide-block-in-print');
            		$('#print-version-all').addClass('hide-block-in-print');
            		$('#print-version-all').removeClass('show-version');
            		$('#print-version-part').addClass('show-version');
            		
            		if ($('#print-' + opt).is(':checked'))
            		    $('#' + opt + '-block').removeClass('hide-block-in-print');	
            		else
            			$('#' + opt + '-block').addClass('hide-block-in-print');
            	}
        	});
        	
        	$('body').on('click', '.print-close-btn', function()
        	{
        	     $('#print-select').toggle();
        	});
        	
        	$('body').on('click', '.print-btn', function()
        	{
        	     $('#print-select').toggle();
        	     window.print();
        	});
        	
        	$('body').on('click', '.print-options-btn', function()
        	{
        	     $('#print-select').toggle();
        	});
        	
        	$(document).keyup(function(e)
            {
              if (e.keyCode == 27)
                    $('#print-select').hide();
            });
            
            $(document).ready(function()
            {
            	$('.print-checkbox').attr('checked', true);
            });
		}
		
		return {
			render: function()
			{
				render();
			},
			$xml: function()
			{
				return $xml;
			}
		};
	}();
})(jQuery);

(function($) {
	Menu = function()
	{
		var $xml = null;
		
		function render()
		{
			$xml = TSK.$xml();
			Render.render($('#side-bar'));
			Render.render($('#print-select'));
		}
		
        function Data()
        {
            var menuList = [];
            
            add('Diagnoosid', 'Diagnoosid');
            add('Uuringud', 'Uuringud');
            add('Operatsioonid', 'Operatsioonid');
            add('Ravimid', 'Ravimid');
            add('MeditsiiniSeadmed', 'Meditsiiniseadmed');
            add('LaboratoorsedUuringud', 'Laboratoorsed uuringud');
            add('Immuniseerimine', 'Immuniseerimine');
            add('StatsionaarsedEpikriisid', 'Statsionaarsed epikriisid');
            add('AmbulatoorsedEpikriisid', 'Ambulatoorsed epikriisid');
            add('Kiirabikaardid', 'Kiirabikaardid');
            add('Broneeringudd', 'Broneeringud');
            add('AntropomeetrilisedNäitajad', 'Antropomeetrilised näitajad');
            add('Terviseriskid', 'Terviseriskid');
            add('Töövõimetuslehed', 'Töövõimetuslehed');
            add('Arstid', 'Arstid');
            
            function add(id, name)
            {
                if ($('#part-' + id).length > 0)
                    menuList.push({
                        id: id,
                        name: name
                    });
            }
            
            return {
                menuList: menuList
            }
        }
        
		return {
			render: function()
			{
				render();
			},
			get data()
			{
			    return new Data();
			}
		};
	}();
})(jQuery);


(function($) {
	Header = function()
	{
		var $xml = null;
		var $patient = null;
		
		function render()
		{
			$xml = TSK.$xml();
			Render.render($('#header'));
			Render.render($('#print-version-part'));
			Render.render($('#print-version-all'));
		}
		
        function Data()
        {
			var $patient = TSK.$patientRole.findBy('patient');
			var firstName = $patient.valueBy('name/given');
            return {
                name: firstName ? firstName + ' ' + $patient.valueBy('name/family') : $patient.text(),
                id: TSK.$patientRole.valueBy('id[starts-with(@root, "1.3.6.1.4.1.28284.6.2.2.")]/@extension'),
                job: $patient.valueBy('ext:patientPerson/ext:asEmployment/ext:jobCode/@displayName'),
                warningList: toWrapperList(TSK.$ClinicalDocument.findBy('ext:completionCode'), function($item) { return {
                    code: $item.valueBy('@ext:code'),
                    text: $item.valueBy('ext:originalText')
                }}),
                caseList: TSK.$ClinicalDocument.valueListBy('setId/@extension'),
                type: TSK.$ClinicalDocument.valueBy('code/@displayName'),
                nr: TSK.$ClinicalDocument.valueBy('id/@extension')
            }
        }
        
		return {
			render: function()
			{
				render();
			},
			get data()
			{
			    return new Data();
			}
		};
	}();
})(jQuery);

(function($) {
	Diagnoses = function()
	{
		var $xml = null;
		var $section = null;
		var $diagnoses = null;
		var group = {};
		var groupList = [];
		var url = 'https://diagnose_url';
		
		function render()
		{
			$xml = TSK.$xml();		
			$section = TSK.$sections.findBy('[code/@code="64572001"]');
			$diagnoses = $section.findBy('entry/observation[interpretationCode]');
			
			$diagnoses.each(function()
			{
			    var $t = $(this);
			    var id = $t.valueBy('value/@code');
			    
			    if (group[id] == undefined)
			     group[id] = [];
			     
			     group[id].push(new Diagnose($t));
			});
			
			for (key in group)
				groupList.push(new DiagnoseGroup(group[key]));
			
			Render.render($('#Diagnoosid-block'));
		}
		
		function DiagnoseGroup(diagnoseList)
		{
		    this.diagnoseList = diagnoseList;
		    
		    return {
		        code: diagnoseList[0].code,
		        name: diagnoseList[0].name,
		        diagnoseList: diagnoseList
		    }
		}
		
		function Diagnose($diagnose)
		{
            this.$diagnose = $diagnose;
			var $externalDocumentId = $diagnose.findBy('reference/externalDocument/id');
			var $author = $diagnose.findBy('author/assignedAuthor');
            
            return {
              code: $diagnose.valueBy('value/@code'),
              name: $diagnose.valueBy('value/@displayName'),
              time: Convert.format($diagnose.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
              refer: {
                name: $diagnose.valueBy('reference/externalDocument/code/@displayName'),
                url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                  TSK.$patientRole.valueBy('id/@root'),
                  TSK.$patientRole.valueBy('id/@extension'),
                  $externalDocumentId.valueBy('@root'),
                  $externalDocumentId.valueBy('@extension')
                )
              },
              doctor: {
                  given: $author.valueBy('assignedPerson/name/given'),
                  family: $author.valueBy('assignedPerson/name/family'),
                  profession: $author.valueBy('ext:asLicencedEntity/ext:id/@assigningAuthorityName')
              },
              interpretationText: $diagnose.valueBy('interpretationCode/@displayName'),
              qualifierText: $diagnose.valueBy('value/qualifier/value/@displayName')
            }							
		}
		
		return {
			render: function()
			{
				render();
			},
			get groupList()
			{
			    return groupList;
			}
		};
	}();
})(jQuery);

(function($) {
	Researches = function()
	{
		var $xml = null;
		var $section = null;
		var $researches = null;
		var researchList = [];
		var url = 'https://research_url';
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="PROC"]');
			$researches = $section.findBy('entry/*');
			researchList = toWrapperList($researches, Research);
			Render.render($('#Uuringud-block'));
		}
		
        function Research($research)
        {
            this.$research = $research;
            
            function TargetSite($targetSite)
            {
                return {
                    name: $targetSite.valueBy('@displayName'),
                    precisionList: $targetSite.valueListBy('qualifier/value/@displayName')
                }
            }
            
            return {
                time: Convert.format($research.valueBy('effectiveTime/@value', 'ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                name: $research.valueBy('code/translation[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.82.")]/@displayName', 'code/@displayName'),
                result: {
                    targetSiteList: toWrapperList($research.findBy('targetSiteCode', 'ext:specimen/ext:productOf/ext:process/ext:targetSiteCode'), TargetSite),
                    //valueList: $research.valueListBy('value/@displayName', 'entryRelationship/observation[not(targetSiteCode)]/value/@displayName'),
                    valueList: $research.exists('value') ? $research.valueListBy('value/@displayName') : $research.valueListBy('entryRelationship/observation[not(targetSiteCode)]/value/@displayName'),
                    textList: $research.valueListBy('text', 'entryRelationship/observation[not(targetSiteCode)]/text').map(function(it) { return it.length > 255 ? (it.substring(0, 255) + '...') : it; })
                },
                result2List: toWrapperList($research.findBy('entryRelationship/observation[targetSiteCode]'), function($observation) { return {
                    targetSite: new TargetSite($observation.findBy('targetSiteCode')),
                    value: $observation.valueBy('value/@displayName'),
                    text: $observation.valueBy('text')
                }}),
                refer: {
                    name: $research.valueBy('reference/externalDocument/code/@displayName'),
                    id: $research.valueBy('reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $research.valueBy('reference/externalDocument/id/@root'),
                        $research.valueBy('reference/externalDocument/id/@extension')
    	            )
                }
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get researchList()
			{
			    return researchList;
			}
		};
	}();
})(jQuery);

(function($) {
	Operations = function()
	{
		var $xml = null;
		var $section = null;
		var $operations = null;
		var operationList = [];
		var url = 'https://operation_url';
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="SUR"]');
			$operations = $section.findBy('entry/procedure'); 
			operationList = toWrapperList($operations, Operation);
			Render.render($('#Operatsioonid-block'));
		}
		
        function Operation($operation)
        {
            this.$operation = $operation;
            
            return {
                time: Convert.format($operation.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                name: $operation.valueBy('code/@displayName'),
                addNameList: $operation.valueListBy('code/qualifier/value/@displayName'), 
                text: $operation.valueBy('text'),
                refer: {
                    name: $operation.valueBy('reference/externalDocument/code/@displayName'),
                    id: $operation.valueBy('reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $operation.valueBy('reference/externalDocument/id/@root'),
                        $operation.valueBy('reference/externalDocument/id/@extension')
    	            )
                }
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get operationList()
			{
			    return operationList;
			}
		};
	}();
})(jQuery);

(function($) {
	Drugs = function()
	{
		var $xml = null;
		var $section = null;
		var $drugs = null;
		var drugList = [];
		var url = 'https://drug_url';
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="DRUG"]');
			$drugs = $section.findBy('entry/substanceAdministration[not(reference/externalDocument/code[@codeSystem="1.3.6.1.4.1.28284.6.2.2.41.1" and @code="3"])]'); 
			drugList = toWrapperList($drugs, Drug);
			Render.render($('#Ravimid-block'));
		}
		
        function Drug($drug)
        {
            this.$drug = $drug;
            var $material = $drug.findBy('consumable/manufacturedProduct/manufacturedMaterial/code');
            var $dose = $drug.findBy('entryRelationship/encounter');
            var TIME_MAP = {};
            
            TIME_MAP['73775008'] = { name: 'Hommikul' };
            TIME_MAP['71997007'] = { name: 'Lõunal' };
            TIME_MAP['3157002'] = { name: 'Õhtul' };
            TIME_MAP['2546009'] = { name: 'Öösel' };
            
            function findDoseTimes($period)
            {
                var valueList = [];
			    
			    Object.keys(TIME_MAP).forEach(function(code)
			    {
			        var value$ = $period.findBy('entryRelationship/act[code/qualifier/value/@code="{0}"]'.format(code));
			        
			        if (value$.length > 0)
			             valueList.push({
			                 name: TIME_MAP[code].name,
			                 value: value$.valueBy('@negationInd') == 'true' ? 'ei' : 'jah'
			             });
			    });
			    
			    return valueList;
            }
            
            return {
                time: Convert.format($drug.valueBy('author/time/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                material: $material.length > 0 ? $material.valueBy('@displayName') : $drug.valueBy('administrationUnitCode/@displayName'),
                dose: {
                    dose: {
                        value: $drug.valueBy('doseQuantity/@value'),
                        unit: $drug.valueBy('doseQuantity/@unit') 
                    },
                    rate: {
                        value: $drug.valueBy('rateQuantity/@value'),
                        unit: $drug.valueBy('rateQuantity/@unit') 
                    },
                    type: $dose.valueBy('code/@displayName'),
                    width: {
                        value: $dose.valueBy('effectiveTime/width/@value'),
                        unit: $dose.valueBy('effectiveTime/period/@value') == '1' ? 'päev' : 'päeva'
                    },
                    periodList: toWrapperList($dose.findBy('entryRelationship/substanceAdministration'), function($period) { return {
                        value: $period.valueBy('effectiveTime/period/@value'),
                        unit: $period.valueBy('effectiveTime/period/@value') == '1' ? 'päev' : 'päeva',
                        text: $period.valueBy('entryRelationship/act[code/qualifier/value/@code="103335007"]/text'),
                        dose: {
                            value: $period.valueBy('doseQuantity/@value'),
                            unit: $period.valueBy('doseQuantity/@unit') 
                        },
                        rate: {
                            value: $period.valueBy('rateQuantity/@value'),
                            unit: $period.valueBy('rateQuantity/@unit') 
                        },
                        timeList: findDoseTimes($period)
                    }}),
                    route: {
                        name: $dose.valueBy('routeCode/@displayName'),
                        text: $dose.valueBy('routeCode/originalText')
                    },
                    text: $dose.valueBy('text')
                },
                diagnose: {
                    code: $drug.valueBy('entryRelationship/observation[code/@code="DGN"]/value/@code')
                },
                status: {
                    time: Convert.format($drug.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    text: $drug.valueBy('entryRelationship/act/code/@displayName')
                },
                refer: {
                    name: $drug.valueBy('reference/externalDocument/code/@displayName'),
                    id: $drug.valueBy('reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $drug.valueBy('reference/externalDocument/id/@root'),
                        $drug.valueBy('reference/externalDocument/id/@extension')
                    )
                }
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get drugList()
			{
			    return drugList;
			}
		};
	}();
})(jQuery);

(function($) {
	Devices = function()
	{
		var $xml = null;
		var $section = null;
		var $devices = null;
		var deviceList = [];
		var url = 'https://device_url';
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="DRUG"]');
			$devices = $section.findBy('entry/substanceAdministration[reference/externalDocument/code[@codeSystem="1.3.6.1.4.1.28284.6.2.2.41.1" and @code="3"]]'); 
			deviceList = toWrapperList($devices, Device);
			Render.render($('#MeditsiiniSeadmed-block'));
		}
		
        function Device($device)
        {
            this.$device = $device;
            var $material = $device.findBy('consumable/manufacturedProduct/manufacturedMaterial/code');
            
            return {
                time: Convert.format($device.valueBy('author/time/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                material: $device.valueBy('administrationUnitCode/@displayName'),
                diagnose: {
                    code: $device.valueBy('entryRelationship/observation[code/@code="DGN"]/value/@code')
                },
                status: {
                    time: Convert.format($device.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    text: $device.valueBy('entryRelationship/act/code/@displayName')
                },
                refer: {
                    name: $device.valueBy('reference/externalDocument/code/@displayName'),
                    id: $device.valueBy('reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $device.valueBy('reference/externalDocument/id/@root'),
                        $device.valueBy('reference/externalDocument/id/@extension')
                    )
                }
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get deviceList()
			{
			    return deviceList;
			}
		};
	}();
})(jQuery);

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
		var url = 'https://analyses_url';

		function render()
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
				
				var id1List = 
    				  $t.exists('ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value')
    				? $t.valueListBy('ext:specimen/ext:productOf/ext:process/ext:effectiveTime/@value')
    				: $t.valueListBy('effectiveTime/@value', 'entryRelationship/*/effectiveTime/@value', 'entryRelationship/*/entryRelationship/*/effectiveTime/@value');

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
			
			<!--Render.render($('#LaboratoorsedUuringud-block'));-->
			hideEmptyRows();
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
		
		function hideEmptyRows()
		{
			$('.analyse-table tr').each(function()
			{
				var $t = $(this);
				
				if ($t.text().trim() == '')
					$t.hide();
			});
		}
		
		function AnalyseGroup(analyseList)
		{
			this.analyseList = analyseList;
			
			console.log(analyseList[0]);
			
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
				analyseList: analyseList,
				refer: {
                    name: analyseList[0].$analyse.valueBy('reference/externalDocument/code/@displayName'),
                    id: analyseList[0].$analyse.valueBy('reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        analyseList[0].$analyse.valueBy('reference/externalDocument/id/@root'),
                        analyseList[0].$analyse.valueBy('reference/externalDocument/id/@extension')
                    )
                }
			}
		}
		
		function AnalyseLevel1($analyse)
		{
			this.$analyse = $analyse;
			var $analysisBlock = $analyse.findBy('entryRelationship');
			
			function findLevel2Analyses()
			{
				var $subAnalyses = $analysisBlock.findBy('procedure', 'observation[code/@code!="ANA"]');
				return toWrapperList($subAnalyses, AnalyseLevel2);
			}
			
			function result()
			{
				var resultList = [];
				var statusCode = $analyse.valueBy('statusCode/@code');
				var $reference = $analysisBlock.findBy('observation[code/@code="ANA"]/referenceRange/observationRange/value');
				
				//
				
				if (Object.keys(STATUS_TEXT).includes(statusCode))
					return [STATUS_TEXT[statusCode]];
				
				//
				
				var $value = $analysisBlock.findBy('observation[code/@code="ANA"]/value');
				
				if ($value.length > 0)
				{
					resultList.push(
					{
						value: shortenedValue(resultValue($value), 250),
						normal: $analyse.valueBy('statusCode/@code') != 'nullified' && checkValue($analyse, $reference, $value)
					});
					
					return resultList;
				}
				
				var $valueList = $analysisBlock.findBy('observation[code/@code="ANA"]/entryRelationship/observation/value');
				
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
				return $analysisBlock.valueBy('observation[code/@code="ANA"]/interpretationCode/originalText', 'observation[code/@code="ANA"]/entryRelationship/observation/interpretationCode/originalText');
			}
			function procedureText()
			{
				return $analyse.valueBy('text');
			}
			function remarkValue()
			{
				return $analysisBlock.valueBy('observation[code/@code="ANA"]/text', 'observation[code/@code="ANA"]/entryRelationship/observation/text');
			}
			
			function referenceValue2()
			{
				var result = '';
				var $reference = $analysisBlock.findBy('observation[code/@code="ANA"]/referenceRange/observationRange', 'observation[code/@code="ANA"]/entryRelationship/observation/referenceRange/observationRange');
				
				result = referenceValue($reference.findBy('value'));
				result += (result != '' ? '\n' : '') + $reference.valueBy('text');
				
				return result;
			}
			
			return {
				code: $analyse.valueBy('code/@code'),
				name: $analyse.valueBy('code/@displayName'),
				resultList: result(),
				unit: $analysisBlock.valueBy('observation[code/@code="ANA"]/value/@unit', 'observation[code/@code="ANA"]/entryRelationship/observation/value/@unit'),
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
			var $analysisBlock = $analyse.findBy('entryRelationship');
			
			function findLevel3Analyses()
			{
				var $subAnalyses = $analysisBlock.findBy('procedure');
				return toWrapperList($subAnalyses, AnalyseLevel3);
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
				
				var $valueList = $analysisBlock.findBy('observation/value');
				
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
				return $analysisBlock.valueBy('observation/interpretationCode/originalText');
			}
			
			function remarkValue()
			{
				return $analysisBlock.valueBy('observation/text');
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
			var $analysisBlock = $analyse.findBy('entryRelationship');
			
			function resultValue2()
			{
				var statusCode = $analyse.valueBy('statusCode/@code');
				var $value = $analysisBlock.findBy('observation/value');
				return Object.keys(STATUS_TEXT).includes(statusCode) ? STATUS_TEXT[statusCode] : resultValue($value);
			}
			
			function textValue()
			{
				return $analysisBlock.valueBy('observation/interpretationCode/originalText');
			}
			
			function remarkValue()
			{
				return $analysisBlock.valueBy('observation/text');
			}
			
			function referenceValue2()
			{
				var result = '';
				var $reference = $analysisBlock.findBy('observation/referenceRange/observationRange');
				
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
				unit: $analysisBlock.valueBy('observation/value/@unit'),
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
			var $specimen = activeAnalyse.$analyse.findBy('ext:specimen');
			return {
				time: Convert.format(activeAnalyse.$analyse.valueBy('performer/time/@value', 'effectiveTime/@value'), 'yyyyMMddhhmm', 'dd.MM.yyyy hh:mm'),
				performer: activeAnalyse.$analyse.valueBy('performer/assignedEntity/representedOrganization/name'),
				substance: $specimen.valueBy('ext:specimenNatural/ext:code/@displayName').toUpperCase(),
				adeque: $specimen.valueBy('ext:subjectOf1/ext:specimenObservationEvent/ext:value/@displayName'),
				text: $specimen.valueBy('ext:specimenNatural/ext:desc'),
				id: $specimen.valueBy('ext:id/@extension'),
				takenTime: Convert.format($specimen.valueBy('ext:productOf/ext:process/ext:effectiveTime/@value'), 'yyyyMMddhhmm', 'dd.MM.yyyy hh:mm')
			}
		}
		
		return {
			render: function()
			{
				render();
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

(function($) {
	Immunisations = function()
	{
		var $xml = null;
		var $section = null;
		var $immunisations = null;
		var immunisationList = [];		
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="IMM"]');
			$immunisations = $section.findBy('entry/procedure'); 
			immunisationList = toWrapperList($immunisations, Immunisation);
			var sorters = { byTime : function(a, b) { return a.time.value < b.time.value ? 1 : -1; } };
			immunisationList.sort(sorters.byTime);
			Render.render($('#Immuniseerimine-block'));
		}
		
        function Immunisation($immunisation)
        {
            this.$immunisation = $immunisation;
            var $material = $immunisation.findBy('entryRelationship//manufacturedMaterial');
            var $dose = $immunisation.findBy('entryRelationship/substanceAdministration/doseQuantity');
            
            return {
                time: {
                    value: $immunisation.valueBy('effectiveTime/@value'),
                    text: Convert.format($immunisation.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy')
                },
                againstList: $immunisation.valueListBy('methodCode/@displayName'),
                substance: {
                    name: $material.valueBy('name'),
                    number: $material.valueBy('lotNumberText'),
                    dose: {
                        value: $dose.valueBy('@value'),
                        unit: $dose.valueBy('@unit')
                    },
                    sequenceNumber: $immunisation.valueBy('entryRelationship/sequenceNumber/@value')
                },
                nextTime: Convert.format($immunisation.valueBy('entryRelationship/procedure[code/@code="171279008"]/effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy')
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get immunisationList()
			{
			    return immunisationList;
			}
		};
	}();
})(jQuery);

(function($) {
	StationaryEpicrises = function()
	{
		var $xml = null;
		var $epicrises = null;
		var epicrisesList = [];
		var $container = null;
		var url = 'https://stationary_epicrise_url';
		
		function render()
		{
			$xml = TSK.$xml();
			$epicrises = TSK.$sections.findBy('[code/@code="HOSP"]');
			epicrisesList = toWrapperList($epicrises, Epicrise);
			$container = $('#StatsionaarsedEpikriisid-block');
			Render.render($container);
			actions();
		}
		
        function Epicrise($epicrise)
        {
            this.$epicrise = $epicrise;
            var $time = $epicrise.findBy('component/section[code/@code="HOSP"]/entry/encounter/effectiveTime');
            var $diagnose = $epicrise.findBy('component/section[code/@code="DGN"]');
            var $doctor = $epicrise.findBy('author/assignedAuthor');
            var $organization = $epicrise.findBy('component/section[code/@code="HOSP"]/entry/encounter/entryRelationship/encounter/performer/assignedEntity/representedOrganization');
            
            function organizationList()
            {
                var result = [];
                
                result.push($epicrise.valueBy('author/assignedAuthor/representedOrganization/name'));
                
                $organization.each(function()
                {
                    var $t = $(this);
                    
                    if ($t.exists('asOrganizationPartOf/wholeOrganization/name'))
                        result.push($t.valueBy('asOrganizationPartOf/wholeOrganization/name'));
                    
                    if ($t.exists('name'))
                        result.push($t.valueBy('name'));
                });
                
                return result;
            }
            
            return {
                time: {
                    start: Convert.format($time.valueBy('low/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    end: Convert.format($time.valueBy('high/@value'), 'yyyyMMdd', 'dd.MM.yyyy')
                },
                diagnose: {
                    code: $diagnose.valueBy('entry/observation[code/@code="DGN"]/value/@code'),
                    text: $diagnose.valueBy('entry/observation[code/@code="DGN"]/value/@displayName')
                },
                doctor: {
                    name: $doctor.valueBy('assignedPerson/name/given') + ' ' + $doctor.valueBy('assignedPerson/name/family'),
                    specialty: $doctor.valueBy('ext:asLicencedEntity/ext:id/@assigningAuthorityName') 
                },
                organizationList: organizationList(),
                $epicrise: $epicrise,
                visits: {
                    $main: $epicrise.findBy('component/section[code/@code="DGN"]'),
                    $anamnesia: $epicrise.findBy('component/section[code/@code="ANAM"]'),
                    $compendium: $epicrise.findBy('component/section[code/@code="SUM"]'),
                    $exitStatus: $epicrise.findBy('component/section[code/@code="STATE"]'),
                    $regime: $epicrise.findBy('component/section[code/@code="REGIME"]')
                },
                refer: {
                    name: $epicrise.valueBy('/entry/act/reference/externalDocument/code/@displayName'),
                    id: $epicrise.valueBy('/entry/act/reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $epicrise.valueBy('/entry/act/reference/externalDocument/id/@root'),
                        $epicrise.valueBy('/entry/act/reference/externalDocument/id/@extension')
                    )
                }
            }
        }
        
		function actions()
		{
		    $container.on('click', '.show-details-action', function()
		    {
		        var $t = $(this);
		        var $tr = $t.closest('tr');
		        var $td = $tr.next().find('> td');
		        var data = Render.getContext($t);
		        
		        if (!$tr.next().is(':visible')) $tr.next().show(); else $tr.next().hide();
		    });
		}
		
		return {
			render: function()
			{
				render();
			},
			get epicrisesList()
			{
			    return epicrisesList;
			}
		};
	}();
})(jQuery);

(function($) {
	HaiglasLõplikKliinilineDiagnoos = function()
	{
		function Data($data)
		{
		    var $values = $data.findBy('/entry/observation[interpretationCode/@code="MAIN"]/value');
		    
            function Cancer()
            {
                var valueList = [];
                var $tnm = $data.findBy('entry/observation[interpretationCode/@code="TNM"]');
                var paikmed = $tnm.valueBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.44.")]/@displayName');
                var $clinicTNM = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.70.")]');
                var $clinicStadium = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.70.")]/urn:qualifier/urn:value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.75.")]');
                var $patalogicTNM = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.71.")]');
                var $patalogicStadium = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.71.")]/qualifier/value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.76.")]');
                var difstage = $tnm.valueBy('value[@codeSystem="1.3.6.1.4.1.28284.6.2.1.42.1"]/@code');
                
                if (paikmed != '')
                    valueList.push(Value(1, 'Paikmed', paikmed));
                
                if ($clinicTNM.length > 0)
                    valueList.push(Value(2, 'Kliinilne TNM', $clinicTNM.valueBy('@code')));
                
                if ($clinicStadium.length > 0)
                    valueList.push(Value(3, 'Kliinilne staadium', $clinicStadium.valueBy('@displayName')));
                
                if ($patalogicTNM.length > 0)
                    valueList.push(Value(4, 'Patoloogiline TNM', $patalogicTNM.valueBy('@code')));
                
                if ($patalogicStadium.length > 0)
                    valueList.push(Value(5, 'Patoloogiline staadium', $patalogicStadium.valueBy('@displayName')));
                
                if (difstage != '')
                    valueList.push(Value(6, 'Diferentseerumisaste', difstage));
                
                function Value(code, name, value)
                {
                    return {
                        code: code,
                        name: name,
                        value: value
                    }
                }
                
                return {
                    valueList: valueList
                }
            }
            
		    return {
		         title: $data.valueBy('title'),
		         valueList: toWrapperList($values, Value),
		         patomorphology: {
                    $main: $data.findBy('entry/observation[interpretationCode/@code="MAIN"]'),
                    compl: { 
                        valueList: toWrapperList($data.findBy('entry/observation[interpretationCode/@code="MAIN_COMPL"]/value'), function($value) { return {
                            code: $value.valueBy('@code'),
                            name: $value.valueBy('@displayName'),
                            text: $value.valueBy('originalText')
                        }})
                    },
                    illness: {
                        $data: $data.findBy('entry/observation[interpretationCode/@code="BY_ILLNESS"]'),
                        valueList: toWrapperList($data.findBy('entry/observation[interpretationCode/@code="BY_ILLNESS"]/value'), function($value) { return {
                            code: $value.valueBy('@code'),
                            name: $value.valueBy('@displayName'),
                            text: $value.valueBy('originalText'),
                            qualifier: $value.valueBy('qualifier/value/@displayName')
                        }})
                    }
                },
                outer: {
                    valueList: toWrapperList($data.findBy('entry/observation[interpretationCode/@code="OUTER"]/value'), function($value) { return {
                        code: $value.valueBy('@code'),
                        name: $value.valueBy('@displayName')
                    }})
                },
                cancer: Cancer()
		    }
		}
		
		function Value($value)
	    {
	        this.$value = $value;
	        
	        return {
	            code: $value.valueBy('@code'),
	            name: $value.valueBy('@displayName'),
	            text: $value.valueBy('originalText'),
	            qualifier: $value.valueBy('qualifier/value/@displayName')
	        }
	    }
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);

(function($) {
	VisiididLõplikKliinilineDiagnoos = function()
	{
		function Data($data)
		{
		    var $values = $data.findBy('/entry/observation[interpretationCode/@code="MAIN"]/value');
		    
            function Cancer()
            {
                var valueList = [];
                var $tnm = $data.findBy('entry/observation[interpretationCode/@code="TNM"]');
                var paikmed = $tnm.valueBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.44.")]/@displayName');
                var $clinicTNM = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.70.")]');
                var $clinicStadium = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.70.")]/urn:qualifier/urn:value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.75.")]');
                var $patalogicTNM = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.71.")]');
                var $patalogicStadium = $tnm.findBy('value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.71.")]/qualifier/value[starts-with(@codeSystem, "1.3.6.1.4.1.28284.6.2.1.76.")]');
                var difstage = $tnm.valueBy('value[@codeSystem="1.3.6.1.4.1.28284.6.2.1.42.1"]/@code');
                
                if (paikmed != '')
                    valueList.push(Value(1, 'Paikmed', paikmed));
                
                if ($clinicTNM.length > 0)
                    valueList.push(Value(2, 'Kliinilne TNM', $clinicTNM.valueBy('@code')));
                
                if ($clinicStadium.length > 0)
                    valueList.push(Value(3, 'Kliinilne staadium', $clinicStadium.valueBy('@displayName')));
                
                if ($patalogicTNM.length > 0)
                    valueList.push(Value(4, 'Patoloogiline TNM', $patalogicTNM.valueBy('@code')));
                
                if ($patalogicStadium.length > 0)
                    valueList.push(Value(5, 'Patoloogiline staadium', $patalogicStadium.valueBy('@displayName')));
                
                if (difstage != '')
                    valueList.push(Value(6, 'Diferentseerumisaste', difstage));
                
                function Value(code, name, value)
                {
                    return {
                        code: code,
                        name: name,
                        value: value
                    }
                }
                
                return {
                    valueList: valueList
                }
            }
            
		    return {
		         title: $data.valueBy('title'),
		         valueList: toWrapperList($values, Value),
		         patomorphology: {
                    $main: $data.findBy('entry/observation[interpretationCode/@code="MAIN"]'),
                    compl: { 
                        valueList: toWrapperList($data.findBy('entry/observation[interpretationCode/@code="MAIN_COMPL"]/value'), function($value) { return {
                            code: $value.valueBy('@code'),
                            name: $value.valueBy('@displayName'),
                            text: $value.valueBy('originalText')
                        }})
                    },
                    illness: {
                        $data: $data.findBy('entry/observation[interpretationCode/@code="BY_ILLNESS"]'),
                        valueList: toWrapperList($data.findBy('entry/observation[interpretationCode/@code="BY_ILLNESS"]/value'), function($value) { return {
                            code: $value.valueBy('@code'),
                            name: $value.valueBy('@displayName'),
                            text: $value.valueBy('originalText'),
                            qualifier: $value.valueBy('qualifier/value/@displayName')
                        }})
                    }
                },
                outer: {
                    valueList: toWrapperList($data.findBy('entry/observation[interpretationCode/@code="OUTER"]/value'), function($value) { return {
                        code: $value.valueBy('@code'),
                        name: $value.valueBy('@displayName')
                    }})
                },
                cancer: Cancer()
		    }
		}
		
		function Value($value)
	    {
	        this.$value = $value;
	        
	        return {
	            code: $value.valueBy('@code'),
	            name: $value.valueBy('@displayName'),
	            text: $value.valueBy('originalText'),
	            qualifier: $value.valueBy('qualifier/value/@displayName')
	        }
	    }
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);

(function($) {
	Patomorphology = function()
	{   
	   function Data($data)
	   {
	        var valueList = [];
	        var diagnoseList = [];
	   
		    var $tnm = $data.findBy('entryRelationship/observation[interpretationCode/@code="TNM"]')
		    var $value1 = $tnm.findBy('value').filter(function() { return $(this).attr('codeSystem').startsWith('1.3.6.1.4.1.28284.6.2.1.42.'); });
		    var $value2 = $tnm.findBy('value[qualifier/value]');
		    var $value3 = $data.findBy('entryRelationship/observation/entryRelationship/observation').filter(function() { return $(this).find('code').attr('codeSystem').startsWith('2.16.840.1.113883.6.'); }).findBy('value');
		    var $value4 = $tnm.findBy('entryRelationship/observation[@negationInd="true"]');
		    var $value5 = $tnm.findBy('entryRelationship/observation');
		    var value6 = $value5.length - $value4.length;
		    var $value7 = $tnm.findBy('value').filter(function() { return $(this).attr('codeSystem').startsWith('1.3.6.1.4.1.28284.6.2.1.296.'); });
		    
		    valueList = [];
		    diagnoseList = toWrapperList($data.findBy('entryRelationship[observation/interpretationCode/@code="PAT"]'), Diagnose);
		    
		    if ($value1.length != 0)
    		    valueList.push(new Value1($value1));
		    
		    if ($value2.length != 0)
    		    valueList.push(new Value2($value2));
    		    
    		if ($value3.length != 0)
    		    valueList.push(new Value3($value3));
    		    
    		if (value6.length != 0)
    		    valueList.push(new Value6(value6, $tnm));
    		    
    		if ($value7.length != 0)
    		    valueList.push(new Value7($value7));
    		
		    return {
		        valueList: valueList,
		        diagnoseList: diagnoseList
		    }
		}
		
		function Value1($value1)
	    {
	        this.$value1 = $value1;
	        
	        return {
	            code: 1,
    		    title: 'Diferentseerumise aste',
    		    value: $value1.valueBy('@displayName')
	        }
	    }
	    
	    function Value2($value2)
	    {
	        this.$value2 = $value2;
	        
	        return {
	            code: 2,
    		    title: 'Pahaloomulise kasvaja levik',
    		    valueList: $value2.valueListBy('@displayName'),
    		    qualifier: $value2.valueBy('qualifier/value/@displayName')
	        }
	    }
	    
	    function Value3($value3)
	    {
	        this.$value3 = $value3;
	        
	        return {
	            code: 3,
    		    title: 'Residuaaltuumor',
    		    value: $value3.valueBy('@displayName')
	        }
	    }
	    
	    function Value6(value6, $tnm)
	    {
	        this.value6 = value6;
	        this.$tnm = $tnm;
	        
	        function value()
	        {
	            if ($tnm.findBy('entryRelationship/observation').filter(function() { return $(this).find('code').attr('codeSystem').startsWith('2.16.840.1.113883.6.'); }).attr('negationInd') == 'false')
	               return ' esineb lümfovaskulaarne invasioon ';
	               
	            else if (!$tnm.findBy('entryRelationship/observation').hasAttr('negationInd'))
	               return ' esineb lümfovaskulaarne invasioon ';
	               
	            else
	               return ' ';
	        }
	        
	        return {
	            code: 6,
    		    title: 'Lümfovaskulaarne invasioon',
    		    value: value()
	        }
	    }
	    
	    function Value7($value7)
	    {
	        this.$value7 = $value7;
	        
	        return {
	            code: 7,
    		    title: 'Staadium',
    		    value: $value7.valueBy('@displayName')
	        }
	    }
	    
	    function Diagnose($diagnose)
	    {
	        this.$diagnose = $diagnose;
	        
	        return {
    		    name: $diagnose.valueBy('observation/value/@displayName')
	        }
	    }
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);

(function($) {
	HaiglasViibimisedAnamnees = function()
	{
		function Data($data)
		{
		    return {
		         title: $data.valueBy('title').trim(),
		         text: {
		             content: $data.valueBy('text/paragraph/content'),
		             itemList: toWrapperList($data.findBy('text/list/item'), TextItem)
		         }
		    }
		}
		
		function TextItem($item)
		{
		    return {
		        caption: $item.valueBy('caption'),
		        content: $item.valueBy('content')
		    }
		}
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);

(function($) {
	HaiglasViibimisedKokkuvõtePatsiendiRavist = function()
	{
		function Data($data)
		{
		    return {
		         title: $data.valueBy('title').trim(),
		         text: {
		             content: $data.valueBy('text/paragraph/content'),
		             itemList: toWrapperList($data.findBy('text/list/item'), TextItem)
		         }
		    }
		}
		
		function TextItem($item)
		{
		    return {
		        caption: $item.valueBy('caption'),
		        content: $item.valueBy('content')
		    }
		}
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);

(function($) {
	HaiglasViibimisedSeisundVäljakirjutamisel = function()
	{
		function Data($data)
		{
		    return {
		         title: $data.valueBy('title').trim(),
		         dec: {
		             code: $data.valueBy('entry/observation[code/@code="DEC"]/@code'),
		             name: $data.valueBy('entry/observation[code/@code="DEC"]/@displayName')
		         },
		         bstate: {
		             code: $data.valueBy('entry/observation[code/@code="BSTATE"]/@code'),
		             name: $data.valueBy('entry/observation[code/@code="BSTATE"]/@displayName')
		         },
		         text: {
		             content: $data.valueBy('text/paragraph/content')
		         },
		         value: $data.valueBy('entry/observation/value/@displayName')
		    }
		}
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);


(function($) {
	HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks = function()
	{
		function Data($data)
		{
		    return {
		         title: $data.valueBy('title').trim(),
		         text: {
		             content: $data.valueBy('text/paragraph/content')
		         }
		    }
		}
	    
		return {
			data: function($data) {
			     return new Data($data);
			}
		};
	}();
})(jQuery);

(function($) {
	AmbulanceEpicrises = function()
	{
		var $xml = null;
		var $epicrises = null;
		var epicrisesList = [];
		var $container = null;
		var url = 'https://ambulance_epicrise_url';
		
		function render()
		{
			$xml = TSK.$xml();
			$epicrises = TSK.$sections.findBy('[code/@code="AMBS"]');
			epicrisesList = toWrapperList($epicrises, Epicrise);
			$container = $('#AmbulatoorsedEpikriisid-block');
			Render.render($container);
			actions();
		}
		
        function Epicrise($epicrise)
        {
            this.$epicrise = $epicrise;
            var $time = $epicrise.findBy('component/section[code/@code="AMBS"]/entry/encounter/effectiveTime');
            var $diagnose = $epicrise.findBy('component/section[code/@code="DGN"]/entry/observation[code/@code="DGN"]');
            var $doctor = $epicrise.findBy('author/assignedAuthor');
            var $organization = $epicrise.findBy('author/assignedAuthor/representedOrganization');
            
            return {
                time: {
                    start: Convert.format($time.valueBy('low/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    end: Convert.format($time.valueBy('high/@value'), 'yyyyMMdd', 'dd.MM.yyyy')
                },
                diagnose: {
                    code: $diagnose.valueBy('value/@code'),
                    text: $diagnose.valueBy('value/@displayName')
                },
                doctor: {
                    name: $doctor.valueBy('assignedPerson/name/given') + ' ' + $doctor.valueBy('assignedPerson/name/family'),
                    specialty: $doctor.valueBy('ext:asLicencedEntity/ext:id/@assigningAuthorityName') 
                },
                organization: $organization.valueBy('name'),
                $epicrise: $epicrise,
                visits: {
                    $main: $epicrise.findBy('component/section[code/@code="DGN"]'),
                    $anamnesia: $epicrise.findBy('component/section[code/@code="ANAM"]'),
                    $compendium: $epicrise.findBy('component/section[code/@code="SUM"]'),
                    $exitStatus: $epicrise.findBy('component/section[code/@code="STATE"]'),
                    $regime: $epicrise.findBy('component/section[code/@code="REGIME"]')
                },
                $objfind: $epicrise.findBy('component/section[code/@code="OBJFIND"]'),
                refer: {
                    name: $epicrise.valueBy('/entry/act/reference/externalDocument/code/@displayName'),
                    id: $epicrise.valueBy('/entry/act/reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $epicrise.valueBy('/entry/act/reference/externalDocument/id/@root'),
                        $epicrise.valueBy('/entry/act/reference/externalDocument/id/@extension')
                    )
                }
            }
        }
        
        function actions()
		{
		    $container.on('click', '.show-details-action', function()
		    {
		        var $t = $(this);
		        var $tr = $t.closest('tr');
		        var data = Render.getContext($t);
		        
		        if (!$tr.next().is(':visible')) $tr.next().show(); else $tr.next().hide();
		    });
		    
        	$('body').on('click', '.nonselectable', function()
        	{
        	    var $t = $(this);
        	    var $tr = $t.closest('tr');
        	    var $item1 = $tr.find('.finding-openable');
        	    var $item2 = $tr.find('.table-cell-cover');
        	    var $item3 = $tr.find('.leid-checkbox');
        	    
        		if ($item3.is(':checked'))
        		{
        		    $item1.addClass('obj-finding');
        			$item2.toggle();
        			$item3.removeAttr('checked');
        		}
        		else
        		{
        		    $item1.removeClass('obj-finding');
        			$item2.toggle();
        			$item3.val(true);
        			$item3.attr('checked', true);
        		}
        	});
        	
        	$('body').on('click', '.leid-list-link', function()
        	{
        	    var $t = $(this);
        	    var $tbody = $t.closest('tr').next().find('tbody');
        		var $text = $t.attr('status_text').split(';');
        		var $labels = $tbody.find('.nonselectable');
        		var $checkbox = $tbody.find('.leid-checkbox:first');
        		
        		if ($checkbox.is(':checked'))
        		{
        			$t.text($text[0]);
        			$labels.click();
        		}
        		else
        		{
        			$t.text($text[1]);
        			$labels.click();
        		}
        	});
		}
		
		return {
			render: function()
			{
				render();
			},
			get epicrisesList()
			{
			    return epicrisesList;
			}
		};
	}();
})(jQuery);


(function($) {
	AmbulanceCards = function() {
		var $xml = null;
		var $cards = null;
		var cardsList = [];
		var $container = null;
		var url = 'https://ambulance_cards_url';

		function render() {
			$xml = TSK.$xml();
			$cards = TSK.$sections.findBy('[code/@code="EC"]');
			cardsList = toWrapperList($cards.findBy('entry'), AmbulanceCard);
			$container = $('#Kiirabikaardid-block');
			Render.render($container);
		}

        function AmbulanceCard($card) {
            this.$card = $card;
            var $time = $card.findBy('observation/effectiveTime/@value');
            var $diagnose = $card.findBy('observation[code/@code="DGN"]');
            var organizationElements = $card.findBy('observation/entryRelationship/observation/entryRelationship[act]');
            var $priority = $card.findBy('observation/entryRelationship[observation/value/@codeSystem="1.3.6.1.4.1.28284.6.2.1.216.1"]/observation/value/@code');
            var $visitResult = $card.findBy('observation/entryRelationship[observation/value/@codeSystem="1.3.6.1.4.1.28284.6.2.1.215.1"]/observation/value/@displayName');

            var filteredOrganizations = findLatestOrganizations(organizationElements);
            const organizations = filteredOrganizations.map(function(org) {
                    return $(org).valueBy('act/performer/assignedEntity/representedOrganization/asOrganizationPartOf/wholeOrganization/name')
                })
                .filter(function(value) { return !!value })
                .filter(function(value, index, self) { return self.indexOf(value) === index });

            return {
                time: {
                    value: $time.valueBy('@value'),
                    text: Convert.format($time.valueBy('@value'), 'yyyyMMdd', 'dd.MM.yyyy')
                },
                diagnose: {
                    code: $diagnose.valueBy('value/@code'),
                    text: $diagnose.valueBy('value/@displayName')
                },
                organizations: organizations,
                priority: $priority.valueBy('@code'),
                visitResult: $visitResult.valueBy('@displayName'),
                refer: {
                    name: $card.valueBy('observation/reference/externalDocument/code/@displayName'),
                    id: $card.valueBy('observation/reference/externalDocument/id/@extension'),
                    url: url + '?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $card.valueBy('observation/reference/externalDocument/id/@root'),
                        $card.valueBy('observation/reference/externalDocument/id/@extension')
                    )
                }
            }
        }

        findLatestOrganizations = function (organizations) {
            if (organizations.length <= 1) return organizations.toArray();
            const sortedOrganizations = organizations.sort(function(a, b) {
                    return $(a).valueBy('act/effectiveTime/@value') === $(b).valueBy('act/effectiveTime/@value') ? 0
                        : $(a).valueBy('act/effectiveTime/@value') < $(b).valueBy('act/effectiveTime/@value') ? 1
                        : -1
                }
            ).toArray();
            const $referenceOrganization = $(sortedOrganizations[0]);
            return sortedOrganizations.filter(function(org) {
                    return $(org).valueBy('act/effectiveTime/@value') !== $referenceOrganization.valueBy('act/effectiveTime/@value')
                }
            );
        }

		return {
			render: function() {
				render();
			},
			get cardsList() {
			    return cardsList;
			}
		};
	}();
})(jQuery);


(function($) {
	ReservationsReferrals = function ()
	{
		var $xml = null;
		var $reservationSection = null;
		var $reservations = null;
		var reservationList = []; 

		var $referralSection = null;
		var $referrals = null;
		var referralList = []; 

		function render()
		{
			$xml = TSK.$xml();
			$reservationSection = TSK.$sections.findBy('[code/@code="BKG"]');
			$reservations = $reservationSection.findBy('entry/observation');
						
			reservationList = toWrapperList($reservations, Reservation);

			$referralSection = TSK.$sections.findBy('[code/@code="REF"]');
			$referrals = $referralSection.findBy('entry/observation');
						
			referralList = toWrapperList($referrals, DoctorReferral);

			Render.render($('#Broneeringudd-block'));
		}
			
		function Reservation($reservation)
        {
            this.$reservation = $reservation;
             
            return {
                service: $reservation.valueBy('code/@displayName'),
                place: $reservation.valueBy('author/assignedAuthor/representedOrganization/name'),
                doctor: $reservation.valueBy('author/assignedAuthor/assignedPerson/name/given') + ' ' +
    
$reservation.valueBy('author/assignedAuthor/assignedPerson/name/family'),
				time: Convert.format($reservation.valueBy('effectiveTime/@value'), 'yyyyMMddhhmm', 'dd.MM.yyyy hh:mm'),
				instruction: $reservation.valueBy('value'),
                refer: {
                    name: 'Saatekiri',
                    id: $reservation.valueBy('reference/externalDocument/id/@extension'),
                    url: 'https://booking_url/?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $reservation.valueBy('reference/externalDocument/id/@root'),
                        $reservation.valueBy('reference/externalDocument/id/@extension')
                    )
                }
             }
        }

		function DoctorReferral($referral)
        {
            this.$referral = $referral;
             
            return {
                service: $referral.valueBy('code/@displayName'),
                place: $referral.valueBy('author/assignedAuthor/representedOrganization/name'),
                doctor: $referral.valueBy('author/assignedAuthor/assignedPerson/name/given') + ' ' +
    
$referral.valueBy('author/assignedAuthor/assignedPerson/name/family'),
				period: Convert.format($referral.valueBy('effectiveTime/low/@value'), 'yyyyMMdd', 'dd.MM.yyyy') + ' - ' + Convert.format($referral.valueBy('effectiveTime/high/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
				reason: $referral.valueBy('text'),
                refer: {
                    name: $referral.valueBy('reference/externalDocument/code/@displayName'),
                    id: $referral.valueBy('reference/externalDocument/id/@extension'),
                    url: 'https://doctors_referral_url/?patsiendi_oid={0}&patsiendi_id={1}&dokumendi_oid={2}&dokumendi_id={3}'.format(
                        TSK.$patientRole.valueBy('id/@root'),
						TSK.$patientRole.valueBy('id/@extension'),
                        $referral.valueBy('reference/externalDocument/id/@root'),
                        $referral.valueBy('reference/externalDocument/id/@extension')
                    )
                }
             }
        }

		return {
			render: function()
			{
				render();
			},
			get reservationList()
			{
			    return reservationList;
			},
			get referralList()
			{
			    return referralList;
			}
		};
	}();
})(jQuery);

(function($) {
	Metrics = function()
	{
		var $xml = null;
		var $section = null;
		var $metricses = null;
		var metricList = [];
		var group = {};
		var groupList = [];
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="METRICS"]');
			$metricses = $section.findBy('entry/observation');
			
			$metricses.each(function()
			{
			    var $t = $(this);
			    var id = $t.valueBy('effectiveTime/@value');
			    
			    if (group[id] == undefined)
			        group[id] = [];
			    
			    group[id].push(new Metric($t));
			});
			
			for (key in group)
				groupList.push(new Group(group[key]));
			
			Render.render($('#AntropomeetrilisedNäitajad-block'));
		}
		
		function Group(metricList)
        {
            this.metricList = metricList;
            
            return {
                time: metricList[0].time,
                metricList: function(code) {
                    return metricList.filter(function(it) { return it.code == code; });
                }
            }
        }
        
        function Metric($metric)
        {
            this.$metric = $metric;
            
            return {
                time: Convert.format($metric.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                code: $metric.valueBy('code/@code'),
                name: $metric.valueBy('code/@displayName'),
                value: {
                    value: $metric.valueBy('code/@code') == '60621009'
                        ? ($metric.valueBy('value/numerator/@value') / $metric.valueBy('value/denominator/@value')).toFixed(2) 
                        : $metric.valueBy('value/@value', 'value/numerator/@value'),
                    unit: $metric.valueBy('value/@unit', 'value/numerator/@unit')
                }
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get groupList()
			{
			    return groupList;
			}
		};
	}();
})(jQuery);

(function($) {
	Risks = function()
	{
		var $xml = null;
		var $entry = null;
		var $risks = null;
		
		function render()
		{
			$xml = TSK.$xml();
			$entry = TSK.$sections.findBy('[code/@code="228272008"]/entry/observation');
			$risks = $entry.findBy('entryRelationship/observation'); 
			Render.render($('#Terviseriskid-block'));
		}
		
		return {
			render: function()
			{
				render();
			},
			get data()
			{
			    return {
			         time: Convert.format($entry.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
			         riskList: toWrapperList($risks, function($risk) { return {
			            question: $risk.valueBy('code/@displayName'),
                        answer: $risk.valueBy('value/@value') == 'true' ? 'Jah' : 'Ei',
                        detailList: toWrapperList($risk.findBy('entryRelationship/observation'), function($detail) { return {
                            question: $detail.valueBy('code/@displayName'),
                            answer: $detail.exists('value/@value') ? $detail.valueBy('value/@value') : $detail.valueBy('value') 
                        }})
			         }})
			    }
			}
		};
	}();
})(jQuery);

(function($) {
	Disability = function()
	{
		var $xml = null;
		var $section = null;
		var $disabilities = null;
		var disabilityList = [];
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="DOC"]');
			$disabilities = $section.findBy('entry/act'); 
			disabilityList = toWrapperList($disabilities, Disability);
			Render.render($('#Töövõimetuslehed-block'));
		}
		
        function Disability($disability)
        {
            this.$disability = $disability;
            var $period = $disability.findBy('entryRelationship/act/effectiveTime');
            var $diagnose = $disability.findBy('entryRelationship/observation[code/@code="DGN"]');
            var $doctor = $disability.findBy('author/assignedAuthor/assignedPerson');
            var $organization = $disability.findBy('author/assignedAuthor/representedOrganization');
            
            return {
                period: {
                    start: Convert.format($period.valueBy('low/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    end: Convert.format($period.valueBy('high/@value'), 'yyyyMMdd', 'dd.MM.yyyy')
                },
                diagnose: {
                    code: $diagnose.valueBy('value/@code'),
                    text: $diagnose.valueBy('value/@displayName')
                },
                doctor: $doctor.valueBy('name/given') + ' ' + $doctor.valueBy('name/family'),
                organization: $organization.valueBy('name')
            }
        }
		
		return {
			render: function()
			{
				render();
			},
			get disabilityList()
			{
			    return disabilityList;
			}
		};
	}();
})(jQuery);

(function($) {
	Doctors = function()
	{
		var $xml = null;
		var $section = null;
		var $doctors = null;
		var doctorList = [];
		
		function render()
		{
			$xml = TSK.$xml();
			$section = TSK.$sections.findBy('[code/@code="PRF"]');
			$doctors = $section.findBy('entry/encounter/author/assignedAuthor'); 
			doctorList = toWrapperList($doctors, Doctor);
			Render.render($('#Arstid-block'));
		}
		
        function Doctor($doctor)
        {
            this.$doctor = $doctor;
            
            return {
                name: $doctor.valueBy('assignedPerson/name/given') + ' ' + $doctor.valueBy('assignedPerson/name/family'),
                speciality: $doctor.valueBy('ext:asLicencedEntity/ext:id/@assigningAuthorityName'),
                organization: $doctor.valueBy('representedOrganization/name'),
                phoneList: $doctor.valueListBy('telecom/@value', 'representedOrganization/telecom/@value').filter(function(it) { return it.startsWith('tel:'); })
            }
        }
        
		return {
			render: function()
			{
				render();
			},
			get doctorList()
			{
			    return doctorList;
			}
		};
	}();
})(jQuery);

(function($) {
	ObjektiivneLeid = function()
	{
        function Data($data)
        {
            var $xml = TSK.$xml();
        
            return {
                $data: $data,
                statusList: toWrapperList($data.findBy('entry/observation[code/@code="64049009"]'), Status),
                indicatorList: findIndicators($data),
                functionGroupList: toWrapperList($data.findBy('entry/observation[code/@code="364644000"]'), function($group) { return {
                    time: Convert.format($group.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    functionList: toWrapperList($group.findBy('entryRelationship/observation'), function($fn) { return {
                        name: $fn.valueBy('code/@displayName'),
                        text: $fn.valueBy('text'),
                        supplyList: toWrapperList($fn.findBy('entryRelationship/supply'), function($supply) { return {
                            code: $supply.valueBy('code/@code'),
                            name: $supply.valueBy('code/@displayName'),
                            text: $supply.valueBy('text')
                        }})
                    }})
                }})
            }
        }
        
        function Status($status)
        {
            var DATA_MAP = {};
            
            DATA_MAP['363789004'] = Value;
            DATA_MAP['364528001'] = Value;
            DATA_MAP['364550000'] = Value;
            DATA_MAP['364108009'] = Value;
            DATA_MAP['363989006'] = Value;
            DATA_MAP['364388004'] = Value;
            DATA_MAP['363926002'] = EyeValue;
            DATA_MAP['364066008'] = HeartValue;
            DATA_MAP['364048003'] = BreathValue;
            DATA_MAP['364142000'] = DigestionValue;
            DATA_MAP['363820009'] = NerveValue;
            DATA_MAP['364561008'] = BoneValue;
            DATA_MAP['364370007'] = Value;
            DATA_MAP['364178005'] = Value;
            DATA_MAP['363870007'] = PsyhValue;
            
			function findValues()
			{
			    var valueList = [];
			    
			    Object.keys(DATA_MAP).forEach(function(code)
			    {
			        var value$ = $status.findBy('entryRelationship/observation[code/@code="{0}"]'.format(code));
			        
			        if (value$.length > 0)
			             valueList.push(new DATA_MAP[code](value$));
			    });
			    
			    return valueList;
			}
			
			function Value($value)
			{
			    return {
			        code: $value.valueBy('code/@code'),
			        isRed: $value.exists('interpretationCode/@code="FINDING"'),
			        name: $value.valueBy('code/@displayName'),
			        text: $value.valueBy('text')
			    }
			}
			
			function EyeValue($value)
			{
			    return {
			        code: $value.valueBy('code/@code'),
			        isRed: $value.exists('interpretationCode/@code="FINDING"'),
			        name: $value.valueBy('code/@displayName'),
			        text: $value.valueBy('text'),
			        valueList: toWrapperList($value.findBy('entryRelationship/observation'), function($value) { return {
			            name: $value.valueBy('code/@displayName'),
			            value: $value.valueBy('value/@value')
			        }})
			    }
			}
			
			function HeartValue($heart)
			{
			    return {
			        code: $heart.valueBy('code/@code'),
			        isRed: $heart.exists('interpretationCode/@code="FINDING"'),
			        name: $heart.valueBy('code/@displayName'),
			        text: $heart.valueBy('text'),
			        pressureList: toWrapperList($heart.findBy('entryRelationship/observation[code/@code="392570002"]'), function($pressure) { return {
			            name: $pressure.valueBy('code/@displayName'),
			            valueList: toWrapperList($pressure.findBy('entryRelationship/observation'), function($value) { return {
			                code: $value.valueBy('code/@code'),
        			        name: $value.valueBy('code/@displayName'),
        			        targetSite: $value.valueBy('targetSiteCode/@displayName'),
        			        value: $value.valueBy('value/@value'),
        			        unit: $value.valueBy('value/@unit')
			            }})
			        }}),
			        pulseList: toWrapperList($heart.findBy('entryRelationship/observation[code/@code="364075005"]'), function($pulse) { return {
			            code: $pulse.valueBy('code/@code'),
        		        name: $pulse.valueBy('code/@displayName'),
        		        value: $pulse.valueBy('value/@value'),
        		        unit: $pulse.valueBy('value/@unit')
			        }})
			    }
			}
			
            return {
                time: Convert.format($status.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                valueList: findValues()
            }
        }
        
        function BreathValue($breath)
		{
		    var $v = $breath.findBy('entryRelationship/observation');
		    
		    function text(value)
		    {
		        return value == 'true' ? 'Ei' : value == 'false' ? 'Jah' : 'Määramata';
		    }
		    
		    return {
		        code: $breath.valueBy('code/@code'),
		        isRed: $breath.exists('interpretationCode/@code="FINDING"'),
		        name: $breath.valueBy('code/@displayName'),
		        text: $breath.valueBy('text'),
		        snoreList: toWrapperList($v.findBy('[code/@code="SNOR"]'), function($snore) { return {
		            name: $snore.valueBy('code/@displayName'),
		            value: text($snore.valueBy('@negationInd'))
		        }}),
		        tiredList: toWrapperList($v.findBy('[code/@code="TIRED"]'), function($tired) { return {
		            name: $tired.valueBy('code/@displayName'),
		            value: text($tired.valueBy('@negationInd'))
		        }}),
		        breathHaltList: toWrapperList($v.findBy('[code/@code="BRHALTS"]'), function($halt) { return {
		            name: $halt.valueBy('code/@displayName'),
		            value: text($halt.valueBy('@negationInd'))
		        }}),
		        vmrList: toWrapperList($v.findBy('[code/@code="VMR"]'), function($vmr) { return {
		            name: $vmr.valueBy('code/@displayName'),
		            value: text($vmr.valueBy('@negationInd'))
		        }})
		    }
		}
		
		function DigestionValue($digestion)
		{
		    var $v = $digestion.findBy('entryRelationship/observation');
		    
		    return {
		        code: $digestion.valueBy('code/@code'),
		        isRed: $digestion.exists('interpretationCode/@code="FINDING"'),
		        name: $digestion.valueBy('code/@displayName'),
		        text: $digestion.valueBy('text'),
		        mouthList: toWrapperList($v.findBy('[code/@code="ORCAV_MUC"]'), function($mouth) { return {
		            name: $mouth.valueBy('code/@displayName'),
		            value: $mouth.valueBy('text')
		        }}),
		        teethList: toWrapperList($v.findBy('[code/@code="TEETH"]'), function($teeth) { return {
		            name: $teeth.valueBy('code/@displayName'),
		            value: $teeth.valueBy('text')
		        }}),
		        stomakList: toWrapperList($v.findBy('[code/@code="ABDPALP"]'), function($stomak) { return {
		            name: $stomak.valueBy('code/@displayName'),
		            value: $stomak.valueBy('text')
		        }})
		    }
		}
		
		function NerveValue($nerve)
		{
		    return {
		        code: $nerve.valueBy('code/@code'),
		        isRed: $nerve.exists('interpretationCode/@code="FINDING"'),
		        name: $nerve.valueBy('code/@displayName'),
		        text: $nerve.valueBy('text'),
		        nerveList: toWrapperList($nerve.findBy('entryRelationship/observation'), function($value) { return {
        	        name: $value.valueBy('code/@displayName'),
        	        value: $value.valueBy('text')
		        }})
		    }
		}
        
        function BoneValue($bone)
		{
		    return {
		        code: $bone.valueBy('code/@code'),
		        isRed: $bone.exists('interpretationCode/@code="FINDING"'),
		        name: $bone.valueBy('code/@displayName'),
		        text: $bone.valueBy('text'),
		        boneList: toWrapperList($bone.findBy('entryRelationship/observation'), function($value) { return {
        	        name: $value.valueBy('code/@displayName'),
        	        value: $value.valueBy('text')
		        }})
		    }
		}
		
		function PsyhValue($psyh)
		{
		    return {
		        code: $psyh.valueBy('code/@code'),
		        isRed: $psyh.exists('interpretationCode/@code="FINDING"'),
		        name: $psyh.valueBy('code/@displayName'),
		        text: $psyh.valueBy('text'),
		        psyhList: toWrapperList($psyh.findBy('entryRelationship/observation'), function($value) { return {
        	        name: $value.valueBy('code/@displayName'),
        	        value: $value.valueBy('text')
		        }})
		    }
		}
		
		function findIndicators($data)
        {
            var indicatorList = [];
            var DATA_MAP = {};
            
            DATA_MAP['363809009'] = Value;
            DATA_MAP['50373000'] = Value;
            DATA_MAP['60621009'] = BodyMassIndexValue;
            DATA_MAP['276361009'] = Value;
            DATA_MAP['420236003'] = Value;
            
            Object.keys(DATA_MAP).forEach(function(code)
		    {
		        var value$ = $data.findBy('entry/observation[code/@code="{0}"]'.format(code));
		        
		        if (value$.length > 0)
		             indicatorList.push(new DATA_MAP[code](value$));
		    });
		    
		    function Value($indicator)
		    {
		        return {
		            code: $indicator.valueBy('code/@code'),
                    name : $indicator.valueBy('code/@displayName'),
                    time: Convert.format($indicator.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    value: $indicator.valueBy('value/@value'),
                    unit: $indicator.valueBy('value/@unit'),
                    qualifier: $indicator.valueBy('code/qualifier/value/@displayName'),
                    text: $indicator.valueBy('text')
                }
		    }
		    
		    function BodyMassIndexValue($indicator)
		    {
		        return {
		            code: $indicator.valueBy('code/@code'),
                    name : $indicator.valueBy('code/@displayName'),
                    time: Convert.format($indicator.valueBy('effectiveTime/@value'), 'yyyyMMdd', 'dd.MM.yyyy'),
                    value: ($indicator.valueBy('value/numerator/@value') / $indicator.valueBy('value/denominator/@value')).toFixed(2),
                    unit: $indicator.valueBy('value/numerator/@unit'),
                    qualifier: $indicator.valueBy('code/qualifier/value/@displayName'),
                    text: $indicator.valueBy('text')
                }
		    }
		    
            return indicatorList;
        }
		
		return {
			data: function($data) {
			    return new Data($data);
			}
		};
	}();
})(jQuery);

function toWrapperList($list, wrapper)
{
    var list = [];
    
    $list.each(function()
    {
        var $t = $(this);
        list.push(new wrapper($t));
    });
    
    return list;
}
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
          background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6ykcErAAAF90lEQVR42qyZy3bjOAxE4+78/78mnV1eQ6c0V9cF2tOL0cJHkikSxKNQAC9//vz5+vp6enq6/Fzf39+/fq7Pz8+8XL/rZX7Xe94wIP+uy//m/Zo5s3Gfwevf9Zj79TKfMHg9ItJ1qtfXVz7zMpnCIuaemzVg3dSMfh858vj078V+mArVsCLjv3+uy8vLi3dTs2Rb3hM7Xje/f//OdNEo2lr3z8/PeeRag9Gc5bM0tkMGH1q0ZMiB/r0wEn98fKwlUWF275E8MnnWzvxeIhOyjTVgbdi6vyxf9HaZjpe2tQ3txaYc/MtWbUQe+SRbjRa97vWDJWJ5gxVeAVEfIyJjLroQOh65NOQNI2L5Xw24XssX8XovxrzovIIXldtrCZ1ajHBGqbYGdnCYn9GzRES9dttIlq3bAcrN66qRLJxVl5NhMauNvRlGmOcIF4sYyTI6IlqRDDbQlMSo1uZO4Ht8WYA5jazXf+ekxip/Vhg2IWPKWkJHW3ZWD2DPzhqniCVZYAW0CxZYXBvIEtwTcXpngd8Wt4+vAt12x3uzbzNNachKBbwqV3kYX2UAFvd1BR282K5WGFswFnMgtMPZwlXUVwCtMSsJlXFYlEi9vL29GYS2kAFSsA180UhZkeRsRvKoGK90mqDO/Zk7iGjvoEKVl1kjE5lw2HBWsHNMBRm51FuyTRD3KqJzQ0lZS05KUd5pT0BDEQtctCesoLRwpiZnjCcB8veaxfNO69+jRZPCTF7i7FApxCL2VDE0FkQgO0pEZ4vMaygA3s1M7akmzv5kRQw2dZifekkCLI64RAEXzXqMTeWIFdSl2lg5hq5csqUXNwzDvmgbMd3EUlRVvlhZNP+C/yTAgtiCiyJ4Jxlj6lg8KlwmyOOWSThHG24qm7+/v4eET9zAVfCxvHQMXXW0cLEod4wSF4woJAlU670aUydwZr04XEWP07EdyTT+jGikxIKVMStrWYXFcycMsbEtP4+UuAqTn7ZGi5UnZmreCj157sxPrsXMaGY1aLe+EdFwhfN5mW2e3bKvqVcT+DJo+UllztP7V0SbJTg2Id5VXMZ2pIGp9UmeXVybbdj63JPMjgldu1TJV+hgPUXE0qX9uKAxwq3ohh+QC+xC+XxF2E0RElycruP93VS1t+BnCar6mf7gvPqAm1YD46C02VwlQIKxnNIZpQB/9lJcoUPG7l0FwAeDoRtR9InCyjmgnHKGS7F3gCwqWOuVR5Vezdxu2k44uDkBxCLanc66KTIGBamqyvOYulcG7tglR1cuOvV866lblN6iUpk+CWbGoht52+g8DG24KYowP7MERrUtZJq2VS9gIoa7j2eApr8INFaGSHpN3Lhecf8ATK54582kS1UwzKLnRpER0Q6bJakeYPDOy3RyIbCVarEdyOfey7ZGs3+z7vUGEct2SSpA9GwPF1K6iq0Ew/KZs2KLCiH+Cjk6/QTQMRVwHe2IzrWmiIgP0o9xjr6tS/pqKwIjJp1nC7RUXaWGO5PbZLNlRk4V5WFbPsWNWfoxIaV+QReOYqQwD92wptuKsTC8TFE+YKS0xx9anFxwCzEzMgr/DAg4e9Ui7N8EO5CZUgSGwX6eKz1sIa0iw8hS+6m6pHinzYcPVA97tqYuORoCFJ1P7x0NZfely9m8o4laYUEIFir9/0dD4QRzRnYbxyrFTBcyMfiPo6FtS3jL7ax1d4iN9m5t/f3RUL05FkKLFWhgBCVZQXq1KzFZ1R/zHOXB0ZBj6MYXSfBZuPLVJHOTIZccXslyPzgackI38emjIXSLDuYZ1gPfcjzNo6EFKLDD6bsPOOiRAB8fDU2nLBNDLLZ9XtQ5Ke3E1wn7fXqFFrN8sHQeVN3LztuWQR03zbxnT5vAfPdoaJvXK4Pfq2Dm0VBRmwdHQ7P0+TXPRwsIKrtsW+J/czRUhxLVqXcXtHpuv7YouK5w2JracDCPhh6cDRbXr2w5SdrNQssXZzTMGSeGzwP5WRjMtvFWtfNoCCQ+CgP3BV20l/lK4nJHitrJO2cDA+gGfasFbE70jwADANrHgK+IzJDLAAAAAElFTkSuQmCC');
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

          .show-more-container:hover{
          background-color: rgba(68, 72, 82, 0.05);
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
          #print-table-body{
          overflow: auto;
          height: 300px;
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
					
					#loading-icon{
						margin-left: 5px;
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
					
					.show-hidden-link {
						margin-top: 5px;
					}
					
					/* inline-table */
					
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
					
					/* analyse */
					
					.analyse-date {
						width: 10%;
					}
					
					.analyse-specimen {
						width: 15%;
					}
					
					.analyse-name {
						width: 25%;
					}
					
					.analyse-result-1 {
						width: 10%;
					}
					
					.analyse-result-2 {
						width: 20%;
					}
					
					.analyse-result-3 {
						width: 50%;
					}
					
					.analyse-unit {
						width: 10%;
						word-break: break-all;
					}
					
					.analyse-reference {
						width: 30%;
					}
					
					.analyse-remark {
						font-style: italic;
						width: 50%;
					}
					
					.analyse-not-normal {
						font-weight: bold;
						color: red;
					}
					
					.analyse-bold {
						font-weight: bold;
					}
					
					.analyse-name-level-2 {
						margin-left: 25px;
						word-break: break-all;
						display: block;
					}
					
					.analyse-name-level-3 {
						margin-left: 50px;
						word-break: break-all;
						display: block;
					}
					
					/* diagnoses */
					
					.diagnoses .refer {
						width: 175px;
						word-break: break-all;
					}
					
					.diagnoses .doctor {
						width: 155px;
						word-break: break-all;
					}
					
					.diagnoses .kind {
						width: 175px;
						word-break: break-all;
					}
					
					.diagnoses .stat {
						width: 170px;
						word-break: break-all;
					}
					
					.diagnose-data tr:not(:first-child) {
						color: grey;
					}
					
					.diagnose-data tr:not(:first-child) td a {
						color: lightblue;
					}
					
					/* researches */
					
					.researches .targetSite {
						width: 150px;
					}
					
					.researches .description {
						width: 330px;
					}
					
					.researches .value {
						width: 150px;
					}
					
					/* drugs */
					
					.drugs.time {
						width: 100px;
					}
					
					/* statuses */
					
					.status.name {
						width: 160px;
					}
					
					.status.checkbox {
						width: 100px;
					}
					
					/* objective status fn */
					
					.fn.time {
						width: 100px;
					}
					
					.fn.name {
						width: 110px;
					}
					
					.fn.text {
						width: 110px;
					}
					
					/* comma list */
					
					.comma-list {
						display: inline;
						list-style: none;
						padding: 0px;
					}
					
					.comma-list li {
						display: inline;
					}
					
					.comma-list li::after {
						content: ", ";
					}
					
					.comma-list li:last-child::after {
						content: "";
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
			<body onLoad="TSK.render()">
				<div id="whole-Page-Wrapper" style="display:none">
					<xsl:call-template name="Print"/>
					<div id="main-container">
						<xsl:call-template name="A"/>
						<xsl:call-template name="Templates"/>
						<xsl:call-template name="PrintPäis"/>
						<xsl:call-template name="Päis"/>
						<xsl:call-template name="Diagnoosid"/>
						<xsl:call-template name="Uuringud"/>
						<xsl:call-template name="Operatsioonid"/>
						<xsl:call-template name="Ravimid"/>
						<xsl:call-template name="MeditsiiniSeadmed"/>
            			<xsl:call-template name="LaboratoorsedUuringud"/>
						<xsl:call-template name="Immuniseerimine"/>
						<xsl:call-template name="StatsionaarsedEpikriisid"/>
						<xsl:call-template name="AmbulatoorsedEpikriisid"/>
						<xsl:call-template name="Kiirabikaardid"/>
						<xsl:call-template name="Broneeringudd"/>
						<xsl:call-template name="AntropomeetrilisedNäitajad"/>
						<xsl:call-template name="Terviseriskid"/>
						<xsl:call-template name="Töövõimetuslehed"/>
						<xsl:call-template name="Arstid"/>
					</div>
				</div>
			</body>
		</html>
	</xsl:template>
	
	<!-- DATA -->
	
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
	
	<xsl:template name="Diagnoosid">
		<div render-if="Diagnoses.groupList.length > 0" id="Diagnoosid-block" class="data-block print-toggle">
			<a id="part-Diagnoosid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Diagnoosid</h2>
			<table class="white-table no-bottom-margin diagnoses sub-data-block">
				<thead>
					<tr>
						<th>Diagnoos</th>
						<th class="refer">Viide</th>
						<th class="doctor">Arsti nimi ja eriala</th>
						<th class="kind">Diagnoosi liik</th>
						<th class="stat">Stat. liik</th>
					</tr>
				</thead>
				<tbody render-each="group in Diagnoses.groupList">
					<tr>
						<td><b>{group.code} - </b><span>{group.name}</span></td>
						<td colspan="5" style="padding:0">
							<table class="inline-table diagnose-data">
								<tbody render-each="diagnose in group.diagnoseList">
									<tr>
										<td class="refer">
											<div>{diagnose.time}</div>
											<div><a render-attr="href: diagnose.refer.url" target="_blank">{diagnose.refer.name}</a></div>
										</td>
										<td class="doctor">{diagnose.doctor.given} {diagnose.doctor.family}<br/>{diagnose.doctor.profession}</td>
										<td class="kind">{diagnose.interpretationText}</td>
										<td class="stat">{diagnose.qualifierText}</td>
									</tr>
								</tbody>
							</table>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Uuringud">
		<div render-if="Researches.researchList.length > 0" id="Uuringud-block" class="data-block print-toggle">
			<a id="part-Uuringud" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Uuringud</h2>
			<table class="white-table no-bottom-margin researches sub-data-block">
				<thead>
					<tr>
						<th>Kuupäev</th>
						<th>Nimetus</th>
						<th class="targetSite">Paige</th>
						<th class="description">Uuringu kirjeldus</th>
						<th class="value">Uuringu tulemus</th>
						<th>Viide</th>
					</tr>
				</thead>
				<tbody render-each="research in Researches.researchList">
					<tr>
						<td>{research.time}</td>
						<td style="word-break:break-all">{research.name}</td>
						<td colspan="3" style="padding:0px;">
							<table class="inline-table">
								<tbody render-if="research.result.targetSiteList.length > 0 || research.result.valueList.length > 0 || research.result.textList.length > 0">
									<tr render-attr="style: research.result2List.length > 0 ? 'border-bottom: 1px #d5d9dc solid' : ''">
										<td class="targetSite">
											<ul class="comma-list" render-each="targetSite in research.result.targetSiteList">
												<li>
													<span>{targetSite.name}</span>
													<span render-if="targetSite.precisionList.length > 0">
														<span> (</span>
														<span>
															<ul class="comma-list" render-each="precision in targetSite.precisionList">
																<li>{precision}</li>
															</ul>
														</span>
														<span>)</span>
													</span>
												</li>
											</ul>
										</td>
										<td class="description">
											<div render-each="text in research.result.textList">
												<div>{text}</div>
											</div>
										</td>
										<td class="value" style="word-break:break-all">
											<div render-each="value in research.result.valueList">
												<div>{value}</div>
											</div>
										</td>
									</tr>
								</tbody>
								<tbody render-each="result2 in research.result2List">
									<tr>
										<td class="targetSite">
											<span>{result2.targetSite.name}</span>
											<span render-if="result2.targetSite.precisionList.length > 0">
												<span> (</span>
												<span>
													<ul class="comma-list" render-each="precision in result2.targetSite.precisionList">
														<li>{precision}</li>
													</ul>
												</span>
												<span>)</span>
											</span>
										</td>
										<td class="description">{result2.text}</td>
										<td class="value" style="word-break:break-all">{result2.value}</td>
									</tr>
								</tbody>
							</table>
						</td>
						<td><a render-attr="href: research.refer.url" target="_blank">{research.refer.name}</a></td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Operatsioonid">
		<div render-if="Operations.operationList.length > 0" id="Operatsioonid-block" class="data-block print-toggle">
			<a id="part-Operatsioonid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Operatsioonid</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th>Kuupäev</th>
						<th>Nimetus</th>
						<th>Kirjeldus</th>
						<th>Viide</th>
					</tr>
				</thead>
				<tbody render-each="operation in Operations.operationList">
					<tr>
						<td>{operation.time}</td>
						<td>
							<div>{operation.name}</div>
							<div render-each="name in operation.addNameList">
								<div>{name}</div>
							</div>
						</td>
						<td>{operation.text}</td>
						<td><a render-attr="href: operation.refer.url" target="_blank">{operation.refer.name}</a></td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Ravimid">
		<div render-if="Drugs.drugList.length > 0" id="Ravimid-block" class="data-block print-toggle">
			<a id="part-Ravimid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Ravimid</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th class="drugs time"
                            style="padding-top: 10px; padding-bottom: 10px;">Ravimi väljakirjutamise/ manustamise kuupäev</th>
						<th>Toimeaine</th>
						<th>Annustamine</th>
						<th>Diagnoosi kood</th>
						<th>Ravimi staatus</th>
						<th>Viide</th>
					</tr>
				</thead>
				<tbody render-each="drug in Drugs.drugList">
					<tr>
						<td>{drug.time}</td>
						<td>{drug.material}</td>
						<td>
							<div render-if="drug.dose.dose.value != ''">{drug.dose.dose.value} {drug.dose.dose.unit} {drug.dose.rate.value} {drug.dose.rate.unit}</div>
							<div render-if="drug.dose.type != ''">
								<b>Ravikuuri tüüp: </b>{drug.dose.type}
							</div>
							<div render-if="drug.dose.width.value != ''">
								<b>Ravikuuri pikkus: </b>{drug.dose.width.value} {drug.dose.width.unit}
							</div>
							<div render-each="period in drug.dose.periodList">
								<br/>
								<div render-if="period.value != ''">
									<b>Periood: </b>{period.value} {period.unit}
								</div>
								<div render-if="period.text != ''">
									<b>Perioodi kirjeldus: </b>{period.text}
								</div>
								<div render-if="period.dose.value != ''">
									<b>Ühekordne annus: </b>{period.dose.value} {period.dose.unit}
								</div>
								<div render-if="period.rate.value != ''">
									<b>Manustamiskordi: </b>{period.rate.value} {period.rate.unit}
								</div>
								<div render-each="time in period.timeList">
									<span><b>{time.name}: </b>{time.value} </span>
								</div>
							</div>
							<div render-if="drug.dose.route.name != ''">
								<br/>
								<b>Manustamisviis: </b>{drug.dose.route.name}<span render-if="drug.dose.route.text != ''">, {drug.dose.route.text}</span>
							</div>
							<div render-if="drug.dose.text != ''">
								<br/>
								{drug.dose.text}
							</div>
						</td>
						<td>{drug.diagnose.code}</td>
						<td>{drug.status.text}<br/>{drug.status.time}</td>
						<td><a render-attr="href: drug.refer.url" target="_blank">{drug.refer.name}</a></td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="MeditsiiniSeadmed">
		<div render-if="Devices.deviceList.length > 0" id="MeditsiiniSeadmed-block" class="data-block print-toggle">
			<a id="part-MeditsiiniSeadmed" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Meditsiiniseadmed</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th>Meditsiiniseadme väljakirjutamise kuupäev</th>
						<th>Meditsiiniseadme rühm</th>
						<th>Diagnoosi kood</th>
						<th>Staatus</th>
						<th>Viide</th>
					</tr>
				</thead>
				<tbody render-each="device in Devices.deviceList">
					<tr>
						<td>{device.time}</td>
						<td>{device.material}</td>
						<td>{device.diagnose.code}</td>
						<td>{device.status.text}<br/>{device.status.time}</td>
						<td><a render-attr="href: device.refer.url" target="_blank">{device.refer.name}</a></td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="LaboratoorsedUuringud">
		<div render-if="Analyses.analyseGroupList.length > 0" id="LaboratoorsedUuringud-block" class="data-block print-toggle">
			<a id="part-LaboratoorsedUuringud" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link analyse-table-link">
				<b class="toggle-link" id="analyse-table-link">Näita andmeid</b>
			</a>
			<h2>Laboratoorsed uuringud</h2>
			<div class="analyseList">
				<table class="white-table analyse-table sub-data-block">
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
					<tbody render-each="analyseGroup in Analyses.analyseGroupList" id="analyse-table-body">
						<tr>
							<td class="analyse-date" style="vertical-align:top;"><div style="margin-top:10px;"><a render-attr="href: analyseGroup.refer.url" target="_blank">{analyseGroup.specimen.time.text}</a></div></td>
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
										<tr render-if="!!analyse1.procedureText">
											<td class="analyse-name"/>
											<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse1.procedureText}</td>
										</tr>
										<tr render-if="analyse1.text != ''">
											<td class="analyse-name"/>
											<td colspan="3" class="analyse-remark">Tulemuse tõlgendus: {analyse1.text}</td>
										</tr>										
										<tr render-if="analyse1.remark != ''">
											<td class="analyse-name"/>
											<td colspan="3" class="analyse-remark">Tulemuse märkus: {analyse1.remark}</td>
										</tr>
										<tr render-if="analyse1.analyseList.length > 0">
											<td colspan="4" style="padding:0px;">
												<table class="white-table inline-table analyse-table">
													<tbody render-each="analyse2 in analyse1.analyseList">
														<tr render-if="Analyses.show1(analyse2)" class="analyse-row-2">
															<td class="analyse-name"><span class="analyse-name-level-2">{analyse2.name}</span></td>
															<td class="analyse-result-1" render-each="result in analyse2.resultList">
																<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
															</td>
															<td class="analyse-unit">{analyse2.unit}</td>
															<td class="analyse-reference">{analyse2.reference}</td>
														</tr>
														<tr render-if="Analyses.show2(analyse2)" class="analyse-row-2">
															<td class="analyse-name"><span class="analyse-name-level-2">{analyse2.name}</span></td>
															<td colspan="2" class="analyse-result-2" render-each="result in analyse2.resultList">
																<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
															</td>
															<td class="analyse-reference">{analyse2.reference}</td>
														</tr>
														<tr render-if="Analyses.show3(analyse2)" class="analyse-row-2">
															<td class="analyse-name"><span class="analyse-name-level-2">{analyse2.name}</span></td>
															<td colspan="3" class="analyse-result-3" render-each="result in analyse2.resultList">
																<div render-attr="class: valuesIf(!result.normal, 'analyse-not-normal', result.bold, 'analyse-bold')">{result.value}</div>
															</td>
														</tr>
														<tr render-if="!!analyse2.procedureText">
															<td class="analyse-name"/>
															<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse2.procedureText}</td>
														</tr>
														<tr render-if="analyse2.text != ''">
															<td class="analyse-name"/>
															<td colspan="3" class="analyse-remark">Tulemuse tõlgendus: {analyse2.text}</td>
														</tr>
														<tr render-if="analyse2.remark != ''">
															<td class="analyse-name"/>
															<td colspan="3" class="analyse-remark">Tulemuse märkus: {analyse2.remark}</td>
														</tr>
														<tr render-if="analyse2.analyseList.length > 0">
															<td colspan="4" style="padding:0px;">
																<table class="white-table inline-table analyse-table">
																	<tbody render-each="analyse3 in analyse2.analyseList">
																		<tr render-if="Analyses.show1(analyse3)" class="analyse-row-3">
																			<td class="analyse-name"><span class="analyse-name-level-3">{analyse3.name}</span></td>
																			<td render-attr="class: valuesIf(true, 'analyse-result-1', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																			<td class="analyse-unit">{analyse3.unit}</td>
																			<td class="analyse-reference">{analyse3.reference}</td>
																		</tr>
																		<tr render-if="Analyses.show2(analyse3)" class="analyse-row-3">
																			<td class="analyse-name"><span class="analyse-name-level-3">{analyse3.name}</span></td>
																			<td colspan="2" render-attr="class: valuesIf(true, 'analyse-result-2', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																			<td class="analyse-reference">{analyse3.reference}</td>
																		</tr>
																		<tr render-if="Analyses.show3(analyse3)" class="analyse-row-3">
																			<td class="analyse-name"><span class="analyse-name-level-3">{analyse3.name}</span></td>
																			<td colspan="3" render-attr="class: valuesIf(true, 'analyse-result-3', !analyse3.result.normal, 'analyse-not-normal')">{analyse3.result.value}</td>
																		</tr>
																		<tr render-if="!!analyse3.procedureText">
																			<td class="analyse-name"/>
																			<td colspan="3" class="analyse-remark">Analüüsi märkus: {analyse3.procedureText}</td>
																		</tr>
																		<tr render-if="analyse3.text != ''">
																			<td class="analyse-name"/>
																			<td colspan="3" class="analyse-remark">Tulemuse tõlgendus: {analyse3.text}</td>
																		</tr>
																		<tr render-if="analyse3.remark != ''">
																			<td class="analyse-name"/>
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
	</xsl:template>
	
	<xsl:template name="Immuniseerimine">
		<div render-if="Immunisations.immunisationList.length > 0" id="Immuniseerimine-block" class="data-block print-toggle">
			<a id="part-Immuniseerimine" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
      <h2 class="no-bottom-margin">Immuniseerimine</h2>
			<table class="white-table no-bottom-margin sub-data-block">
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
				<tbody render-each="immunisation in Immunisations.immunisationList">
					<tr>
						<td>{immunisation.time.text}</td>
						<td>
							<ul class="comma-list" render-each="against in immunisation.againstList">
								<li>{against}</li>
							</ul>
						</td>
						<td>{immunisation.substance.name}</td>
						<td>{immunisation.substance.number}</td>
						<td>{immunisation.substance.dose.value} {immunisation.substance.dose.unit}</td>
						<td>{immunisation.substance.sequenceNumber}</td>
						<td>{immunisation.nextTime}</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="StatsionaarsedEpikriisid">
		<div render-if="StationaryEpicrises.epicrisesList.length > 0" id="StatsionaarsedEpikriisid-block" class="data-block print-toggle">
			<a id="part-StatsionaarsedEpikriisid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Statsionaarsed epikriisid</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th style="width:120px">Aeg</th>
						<th>Põhidiagnoos</th>
						<th>Arsti nimi ja eriala</th>
						<th>Asutus</th>
						<th style="width:150px">Viide</th>
					</tr>
				</thead>
				<tbody render-each="epicrise in StationaryEpicrises.epicrisesList">
					<tr>
						<td><a class="show-details-action">{epicrise.time.start} - {epicrise.time.end}</a></td>
						<td>{epicrise.diagnose.code} - {epicrise.diagnose.text}</td>
						<td>{epicrise.doctor.name} {epicrise.doctor.specialty}</td>
						<td>
							<ul class="comma-list" render-each="organization in epicrise.organizationList">
								<li>{organization}</li>
							</ul>
						</td>
						<td><a render-attr="href: epicrise.refer.url" target="_blank">{epicrise.refer.name}</a></td>
					</tr>
					<tr class="details" style="display:none;">
						<td colspan="5" style="background-color:#F3F3F3;">
							<div render-template="Template-HaiglasLõplikKliinilineDiagnoos" render-data="data: HaiglasLõplikKliinilineDiagnoos.data(epicrise.visits.$main)"></div>
							<div render-template="Template-HaiglasViibimisedAnamnees" render-data="data: HaiglasViibimisedAnamnees.data(epicrise.visits.$anamnesia)"></div>
							<div render-template="Template-HaiglasViibimisedKokkuvõtePatsiendiRavist" render-data="data: HaiglasViibimisedKokkuvõtePatsiendiRavist.data(epicrise.visits.$compendium)"></div>
							<div render-template="Template-HaiglasViibimisedSeisundVäljakirjutamisel" render-data="data: HaiglasViibimisedSeisundVäljakirjutamisel.data(epicrise.visits.$exitStatus)"></div>
							<div render-template="Template-HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks" render-data="data: HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks.data(epicrise.visits.$regime)"></div>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>

	<xsl:template name="AmbulatoorsedEpikriisid">
		<div render-if="AmbulanceEpicrises.epicrisesList.length > 0" id="AmbulatoorsedEpikriisid-block" class="data-block print-toggle">
			<a id="part-AmbulatoorsedEpikriisid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Ambulatoorsed epikriisid</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th style="width:120px">Aeg</th>
						<th>Põhidiagnoos</th>
						<th>Arsti nimi ja eriala</th>
						<th>Asutus</th>
						<th style="width:150px">Viide</th>
					</tr>
				</thead>
				<tbody render-each="epicrise in AmbulanceEpicrises.epicrisesList">
					<tr>
						<td><a class="show-details-action">{epicrise.time.start} - {epicrise.time.end}</a></td>
						<td>{epicrise.diagnose.code} - {epicrise.diagnose.text}</td>
						<td>{epicrise.doctor.name} {epicrise.doctor.specialty}</td>
						<td>{epicrise.organization}</td>
						<td><a render-attr="href: epicrise.refer.url" target="_blank">{epicrise.refer.name}</a></td>
					</tr>
					<tr class="details" style="display:none;">
						<td colspan="5" style="background-color:#F3F3F3;">
							<div render-template="Template-VisiididLõplikKliinilineDiagnoos" render-data="data: VisiididLõplikKliinilineDiagnoos.data(epicrise.visits.$main)"></div>
							<div render-template="Template-HaiglasViibimisedAnamnees" render-data="data: HaiglasViibimisedAnamnees.data(epicrise.visits.$anamnesia)"></div>
							<div render-template="Template-HaiglasViibimisedKokkuvõtePatsiendiRavist" render-data="data: HaiglasViibimisedKokkuvõtePatsiendiRavist.data(epicrise.visits.$compendium)"></div>
							<div render-template="Template-ObjektiivneLeid" render-data="data: ObjektiivneLeid.data(epicrise.$objfind)"></div>
							<div render-template="Template-HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks" render-data="data: HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks.data(epicrise.visits.$regime)"></div>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>

	<xsl:template name="Kiirabikaardid">
		<div render-if="AmbulanceCards.cardsList.length > 0" id="Kiirabikaardid-block" class="data-block print-toggle">
			<a id="part-Kiirabikaardid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Kiirabikaardid</h2>
            <table class="white-table no-bottom-margin sub-data-block">
                <thead>
                    <tr>
                        <th>Kuupäev</th>
                        <th>Põhidiagnoos</th>
                        <th>Prioriteet</th>
                        <th>Visiidi tulemus</th>
                        <th>Viide</th>
                    </tr>
                </thead>
                <tbody render-each="card in AmbulanceCards.cardsList">
                    <tr>
                        <td>{card.time.text}</td>
                        <td><b>{card.diagnose.code}</b> - {card.diagnose.text}</td>
                        <td>{card.priority ? card.priority : '-'}</td>
                        <td style="padding-top: 10px; padding-bottom: 10px">
                            {card.visitResult}
                            <div render-each="organization in card.organizations">
                                <p>{organization}</p>
                            </div>
                        </td>
                        <td><a render-attr="href: card.refer.url" target="_blank">{card.refer.name}</a></td>
                    </tr>
                </tbody>
            </table>
		</div>
	</xsl:template>

	<xsl:template name="Broneeringudd">
		<div render-if="ReservationsReferrals.reservationList.length + ReservationsReferrals.referralList.length > 0"
             id="Broneeringudd-block" class="data-block print-toggle">
			<a id="part-Broneeringudd" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Broneeringud ja saatekirjad</h2>
            <div render-if="ReservationsReferrals.reservationList.length === 0"
                 class="no-bottom-margin sub-data-block">
                <caption  style="text-align:left; padding-bottom: 5px;"><b>Broneeringud puuduvad</b></caption>
            </div>
			<table render-if="ReservationsReferrals.reservationList.length > 0"
                   class="white-table no-bottom-margin sub-data-block">
				<caption  style="text-align:left; padding-bottom: 5px;"><b>Broneeringud</b></caption>
				<thead>
					<tr>
						<th>Teenus</th>
						<th>Tervishoiuasutus</th>
						<th>Arst</th>
						<th style="min-width: 150px;">Vastuvõtuaeg</th>
						<th>Juhis ettevalmistuseks</th>
						<th>Viide</th>
					</tr>
				</thead>
				<tbody render-each="reservation in ReservationsReferrals.reservationList">
					<tr>
						<td>{reservation.service}</td>
						<td>{reservation.place}</td>
						<td>{reservation.doctor}</td>
						<td>{reservation.time}</td>
						<td>{reservation.instruction}</td>
						<td><a render-attr="href: reservation.refer.url" target="_blank">{reservation.refer.id ? reservation.refer.name : ''}</a></td>
					</tr>
				</tbody>
			</table>
            <div render-if="ReservationsReferrals.referralList.length === 0"
                 class="no-bottom-margin sub-data-block"
                 style="padding-top: 5px;">
                <caption  style="text-align:left; padding-bottom: 10px;"><b>Saatekirjad puuduvad</b></caption>
            </div>
			<table render-if="ReservationsReferrals.referralList.length > 0"
                   class="white-table no-bottom-margin sub-data-block">
				<caption  style="text-align:left; padding-bottom: 5px; margin-top: 15px;"><b>Saatekirjad</b></caption>
				<thead>
					<tr>
						<th>Teenus</th>
						<th>Tervishoiuasutus</th>
						<th>Arst</th>
						<th>Kehtivuse periood</th>
						<th>Suunamise põhjus</th>
						<th>Viide</th>
					</tr>
				</thead>
				<tbody render-each="referral in ReservationsReferrals.referralList">
					<tr>
						<td>{referral.service}</td>
						<td>{referral.place}</td>
						<td>{referral.doctor}</td>
						<td style="min-width: 250px;">{referral.period}</td>
						<td>{referral.reason}</td>
						<td><a render-attr="href: referral.refer.url" target="_blank">{referral.refer.name}</a></td>
					</tr>
				</tbody>
			</table>			
		</div>			
	</xsl:template>
	
	<xsl:template name="AntropomeetrilisedNäitajad">
		<div render-if="Metrics.groupList.length > 0" id="AntropomeetrilisedNäitajad-block" class="data-block print-toggle">
			<a id="part-AntropomeetrilisedNäitajad" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Antropomeetrilised näitajad</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th>Kuupäev</th>
						<th>Kehakaal</th>
						<th>Pikkus</th>
						<th>Kehamassiindeks</th>
						<th>Vööümbermõõt</th>
						<th>Kaelaümbermõõt</th>
					</tr>
				</thead>
				<tbody render-each="group in Metrics.groupList">
					<tr>
						<td>{group.time}</td>
						<td>
							<ul class="comma-list" render-each="metric in group.metricList('363809009')">
								<li>{metric.value.value} {metric.value.unit}</li>
							</ul>
						</td>
						<td>
							<ul class="comma-list" render-each="metric in group.metricList('50373000')">
								<li>{metric.value.value} {metric.value.unit}</li>
							</ul>
						</td>
						<td>
							<ul class="comma-list" render-each="metric in group.metricList('60621009')">
								<li>{metric.value.value} {metric.value.unit}/m<sup>2</sup></li>
							</ul>
						</td>
						<td>
							<ul class="comma-list" render-each="metric in group.metricList('276361009')">
								<li>{metric.value.value} {metric.value.unit}</li>
							</ul>
						</td>
						<td>
							<ul class="comma-list" render-each="metric in group.metricList('420236003')">
								<li>{metric.value.value} {metric.value.unit}</li>
							</ul>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Terviseriskid">
		<div render-if="Risks.data.riskList.length > 0" id="Terviseriskid-block" class="data-block print-toggle">
			<a id="part-Terviseriskid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Terviseriskid</h2>
			<p class="sub-data-block"><b>Tervisedeklaratsiooni kuupäev: </b>{Risks.data.time}</p>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th style="width:400px">Terviserisk</th>
						<th style="width:112px">Vastus</th>
						<th style="width:300px">Täpsustus</th>
						<th style="width:213px">Vastus</th>
					</tr>
				</thead>
				<tbody render-each="risk in Risks.data.riskList">
					<tr>
						<td>{risk.question}</td>
						<td>{risk.answer}</td>
						<td colspan="2" style="padding:0px;">
							<table class="inline-table">
								<tbody render-each="detail in risk.detailList">
									<tr>
										<td style="width:300px">{detail.question}</td>
										<td style="width:213px">{detail.answer}</td>
									</tr>
								</tbody>
							</table>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Töövõimetuslehed">
		<div render-if="Disability.disabilityList.length > 0" id="Töövõimetuslehed-block" class="data-block print-toggle">
			<a id="part-Töövõimetuslehed" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Töövõimetuslehed</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th>TVL alguskuupäev</th>
						<th>TVL lõpukuupäev</th>
						<th>Põhihaiguse diagnoos</th>
						<th>Arst ja asutus</th>
					</tr>
				</thead>
				<tbody render-each="disability in Disability.disabilityList">
					<tr>
						<td>{disability.period.start}</td>
						<td>{disability.period.end}</td>
						<td>{disability.diagnose.code} - {disability.diagnose.text}</td>
						<td>{disability.doctor}, {disability.organization}</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Arstid">
		<div render-if="Doctors.doctorList.length > 0" id="Arstid-block" class="data-block print-toggle">
			<a id="part-Arstid" class="bookmarklink"/>
			<hr/>
			<a class="right hide-in-print show-hidden-link">
				<b class="toggle-link">Näita andmeid</b>
			</a>
			<h2 class="no-bottom-margin">Arstid</h2>
			<table class="white-table no-bottom-margin sub-data-block">
				<thead>
					<tr>
						<th>Nimi</th>
						<th>Eriala</th>
						<th>Tervishoiuasutuse nimi</th>
						<th>Kontaktandmed</th>
					</tr>
				</thead>
				<tbody render-each="doctor in Doctors.doctorList">
					<tr>
						<td>{doctor.name}</td>
						<td>{doctor.speciality}</td>
						<td>{doctor.organization}</td>
						<td>
							<ul class="comma-list" render-each="phone in doctor.phoneList">
								<li>{phone}</li>
							</ul>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Templates">
		<div id="Template-HaiglasLõplikKliinilineDiagnoos" style="display:none">
			<a id="part-diagnoos" class="bookmarklink"/>
			<h3 class="top-margin blue-text">{data.title}</h3>
			<!-- TODO if MAIN exists -->
			<table class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaigus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</thead>
				<tbody render-each="value in data.valueList">
					<tr>
						<td>{value.text}</td>
						<td><b>{value.code} - </b>{value.name}</td>
						<td class="diagnosis-table-last-cell table-text-center">
							<b>{value.qualifier}</b>
						</td>
					</tr>
				</tbody>
			</table>
			<div render-template="Template-patomorphologyTable" render-data="data: Patomorphology.data(data.patomorphology.$main)"></div>
			<table class="white-table no-bottom-margin">
				<tbody render-if="data.patomorphology.compl.valueList.length > 0">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaiguse tüsistused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</tbody>
				<tbody render-each="value in data.patomorphology.compl.valueList">
					<tr>
						<td>{value.text}</td>
						<td><b>{value.code} - </b><span>{value.name}</span></td>
						<td class="diagnosis-table-last-cell table-text-center"><b/></td>
					</tr>
				</tbody>
				<tbody render-if="data.patomorphology.illness.valueList.length > 0">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Kaasuvad haigused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</tbody>
				<tbody render-each="value in data.patomorphology.illness.valueList">
					<tr>
						<td>{value.text}</td>
						<td><b>{value.code} - </b><span>{value.name}</span></td>
						<td class="diagnosis-table-last-cell table-text-center"><b>{value.qualifier}</b></td>
					</tr>
				</tbody>
			</table>
			<div render-template="Template-patomorphologyTable" render-data="data: Patomorphology.data(data.patomorphology.illness.$data)"></div>
			<table render-if="data.outer.valueList.length > 0" class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header-diagnoos">
						<td colspan="3">Välispõhjus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</thead>
				<tbody render-each="value in data.outer.valueList">
					<tr id="row_valispohjused">
						<td/>
						<td><b>{value.code} - </b><span>{value.name}</span></td>
						<td class="diagnosis-table-last-cell"/>
					</tr>
				</tbody>
			</table>
			<table render-if="data.cancer.valueList.length > 0" class="white-table">
				<thead>
					<tr class="sub-header blue-text">
						<td render-attr="colspan: data.cancer.valueList.length">Pahaloomulise kasvaja levik</td>
					</tr>
					<tr render-each="value in data.cancer.valueList">
						<th>{value.name}</th>
					</tr>
				</thead>
				<tbody>
					<tr render-each="value in data.cancer.valueList">
						<td render-attr="class: value.code == 6 ? 'table-text-center' : ''">{value.value}</td>
					</tr>
				</tbody>
			</table>
		</div>
		<div id="Template-VisiididLõplikKliinilineDiagnoos" style="display:none">
			<a id="part-diagnoos" class="bookmarklink"/>
			<h3 class="sub-header blue-text">{data.title}</h3>
			<!-- TODO if MAIN exists -->
			<table class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaigus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</thead>
				<tbody render-each="value in data.valueList">
					<tr>
						<td>{value.text}</td>
						<td><b>{value.code} - </b>{value.name}</td>
						<td class="diagnosis-table-last-cell table-text-center">
							<b>{value.qualifier}</b>
						</td>
					</tr>
				</tbody>
			</table>
			<div render-template="Template-patomorphologyTable" render-data="data: Patomorphology.data(data.patomorphology.$main)"></div>
			<table class="white-table no-bottom-margin">
				<tbody render-if="data.patomorphology.compl.valueList.length > 0">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Põhihaiguse tüsistused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</tbody>
				<tbody render-each="value in data.patomorphology.compl.valueList">
					<tr>
						<td>{value.text}</td>
						<td><b>{value.code} - </b><span>{value.name}</span></td>
						<td class="diagnosis-table-last-cell table-text-center"><b/></td>
					</tr>
				</tbody>
				<tbody render-if="data.patomorphology.illness.valueList.length > 0">
					<tr class="sub-header-diagnoos">
						<td colspan="3">Kaasuvad haigused</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</tbody>
				<tbody render-each="value in data.patomorphology.illness.valueList">
					<tr>
						<td>{value.text}</td>
						<td><b>{value.code} - </b><span>{value.name}</span></td>
						<td class="diagnosis-table-last-cell table-text-center"><b>{value.qualifier}</b></td>
					</tr>
				</tbody>
			</table>
			<div render-template="Template-patomorphologyTable" render-data="data: Patomorphology.data(data.patomorphology.illness.$data)"></div>
			<table render-if="data.outer.valueList.length > 0" class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header-diagnoos">
						<td colspan="3">Välispõhjus</td>
					</tr>
					<tr>
						<th>Kliiniline diagnoos</th>
						<th>RHK-10 kood ja nimetus</th>
						<th class="diagnosis-table-last-cell">Statistiline liik</th>
					</tr>
				</thead>
				<tbody render-each="value in data.outer.valueList">
					<tr id="row_valispohjused">
						<td/>
						<td><b>{value.code} - </b><span>{value.name}</span></td>
						<td class="diagnosis-table-last-cell"/>
					</tr>
				</tbody>
			</table>
			<table render-if="data.cancer.valueList.length > 0" class="white-table">
				<thead>
					<tr class="sub-header blue-text">
						<td render-attr="colspan: data.cancer.valueList.length">Pahaloomulise kasvaja levik</td>
					</tr>
					<tr render-each="value in data.cancer.valueList">
						<th>{value.name}</th>
					</tr>
				</thead>
				<tbody>
					<tr render-each="value in data.cancer.valueList">
						<td render-attr="class: value.code == 6 ? 'table-text-center' : ''">{value.value}</td>
					</tr>
				</tbody>
			</table>
		</div>
		<div id="Template-patomorphologyTable" style="display:none">
			<table render-if="data.valueList.length > 0" class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header-diagnoos">
						<td colspan="5">Kasvaja andmed</td>
					</tr>
					<tr render-each="value in data.valueList">
						<th>{value.title}</th>
					</tr>
				</thead>
				<tbody>
					<tr render-each="value in data.valueList">
						<td>
							<div render-attr="class: valuesIf(value.code == 7, 'diagnosis-table-last-cell table-text-center')">
								<div render-if="value.code == 2">
									<div render-each="item in value.valueList">
										<span>{value.qualifier}{item} </span>
									</div>
								</div>
								<div render-if="value.code != 2">
									{value.value}
								</div>
							</div>
						</td>
					</tr>
				</tbody>
			</table>
			<table render-if="data.diagnoseList.length > 0" class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header-diagnoos">
						<td>Patomorfoloogiline diagnoos</td>
					</tr>
				</thead>
				<tbody render-each="diagnose in data.diagnoseList">
					<tr>
						<td>{diagnose.name}</td>
					</tr>
				</tbody>
			</table>
		</div>
		<div id="Template-HaiglasViibimisedAnamnees" style="display:none">
			<h3 class="top-margin blue-text">{data.title}</h3>
			<p class="text-content">{data.text.content}</p>
			<div render-each="item in data.text.itemList">
				<p class="text-content">{item.caption}<br/>{item.content}</p>
			</div>
		</div>
		<div id="Template-HaiglasViibimisedKokkuvõtePatsiendiRavist" style="display:none">
			<h3 class="top-margin blue-text">{data.title}</h3>
			<p class="text-content">{data.text.content}</p>
			<div render-each="item in data.text.itemList">
				<p class="text-content">{item.caption}<br/>{item.content}</p>
			</div>
		</div>
		<div id="Template-HaiglasViibimisedSeisundVäljakirjutamisel" style="display:none">
			<h3 class="top-margin blue-text">{data.title}</h3>
			<p render-if="data.dec.code != ''" class="text-content">{data.dec.code} - {data.dec.name}</p>
			<p render-if="data.dec.code != ''" class="text-content">{data.bstate.code} - {data.bstate.name}</p>
			<p render-if="data.text.content != ''" class="text-content">{data.text.content}</p>
			<p render-if="data.value != ''" class="text-content">{data.value}</p>
		</div>
		<div id="Template-HaiglasViibimisedRežiimiJaRavialasedSoovitusedShTaastusraviks" style="display:none">
			<h3 render-if="data.title != ''" class="top-margin blue-text">{data.title}</h3>
			<p render-if="data.text.content != ''" class="text-content">{data.text.content}</p>
		</div>
		<div id="Template-ObjektiivneLeid" style="display:none">
			<table render-if="data.statusList.length > 0" class="white-table no-bottom-margin">
				<thead>
					<tr class="sub-header blue-text">
						<td colspan="4">Objektiivne leid</td>
					</tr>
				</thead>
				<tbody render-each="status in data.statusList">
					<tr>
						<th>Kuupäev</th>
						<th class="status name">Üldseisund</th>
						<th>Üldseisundi kirjeldus</th>
						<th class="status checkbox hide-in-print table-text-center">
							<!--a class="leid-list-link toggle-link" block_name="leid{position()}" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a-->
							<!-- TODO position -->
							<a class="leid-list-link toggle-link" block_name="leid" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
						</th>
					</tr>
					<tr>
						<td>{status.time}</td>
						<td colspan="3" style="padding:0">
							<table class="inline-table">
								<tbody render-each="value in status.valueList">
									<tr render-if="['363789004', '364528001', '364550000', '364108009', '363989006', '364388004', '364370007', '364178005'].includes(value.code)">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											{value.text}
										</td>
										<td class="status checkbox hide-in-print table-text-center"/>
									</tr>
									<tr render-if="value.code == '363926002'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<span render-each="value2 in value.valueList">
													<span>{value2.name}: {value2.value}</span><br/>
												</span>
												<br/>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
									<tr render-if="value.code == '364066008'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<span render-each="pressure in value.pressureList">
													<span>{pressure.name}</span><br/>
													<span render-each="value in pressure.valueList">
														<span>{value.name}, {value.targetSite}: {value.value} {value.unit}</span><br/>
													</span>
												</span>
												<span render-each="pulse in value.pulseList">
													<span>{pulse.name}: {pulse.value} {pulse.unit}</span><br/>
												</span>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
									<tr render-if="value.code == '364048003'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<!-- norskamine -->
												<span render-each="snore in value.snoreList">
													<span>{snore.name}: {snore.value}</span><br/>
												</span>
												<!-- sage väsimus -->
												<span render-each="tired in value.tiredList">
													<span>{tired.name}: {tired.value}</span><br/>
												</span>
												<!--hingamisseisakud-->
												<span render-each="halt in value.breathHaltList">
													<span>{halt.name}: {halt.value}</span><br/>
												</span>
												<!--visuaalne mandibulaarne retrognaatia-->
												<span render-each="vmr in value.vmrList">
													<span>{vmr.name}: {vmr.value}</span><br/>
												</span>
												<br/>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
									<tr render-if="value.code == '364142000'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<span render-each="mouth in value.mouthList">
													<span>{mouth.name}: {mouth.value}</span><br/>
												</span>
												<span render-each="teeth in value.teethList">
													<span>{teeth.name}: {teeth.value}</span><br/>
												</span>
												<span render-each="stomak in value.stomakList">
													<span>{stomak.name}: {stomak.value}</span><br/>
												</span>
												<br/>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
									<tr render-if="value.code == '363820009'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<span render-each="nerve in value.nerveList">
													<span>{nerve.name}: {nerve.value}</span><br/>
												</span>
												<br/>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
									<tr render-if="value.code == '364561008'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<span render-each="bone in value.boneList">
													<span>{bone.name}: {bone.value}</span><br/>
												</span>
												<br/>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
									<tr render-if="value.code == '363870007'">
										<td render-attr="class: value.isRed ? 'status name red-left-border' : 'status name'">
											{value.name}
										</td>
										<td>
											<p class="finding-openable obj-finding">
												<span render-each="psyh in value.psyhList">
													<span>{psyh.name}: {psyh.value}</span><br/>
												</span>
												<br/>
												{value.text}
												<span class="table-cell-cover"> </span>
											</p>
										</td>
										<td class="hide-in-print table-text-center">
											<input type="checkbox" class="leid-checkbox opening-checkbox"/>
											<label class="nonselectable"/>
										</td>
									</tr>
								</tbody>
							</table>
						</td>
					</tr>
				</tbody>
			</table>
			<!-- Antropomeetrilised näitajad -->
			<table render-if="data.indicatorList.length > 0" class="white-table no-bottom-margin">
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
				<tbody render-each="indicator in data.indicatorList">
					<tr render-if="indicator.code != '60621009'">
						<td>{indicator.time}</td>
						<td>{indicator.name}</td>
						<td>{indicator.value} {indicator.unit}</td>
						<td>
							<span render-if="indicator.qualifier != ''">
								Vanusegrupp {indicator.qualifier}<br/>
							</span>
							{indicator.text}
						</td>
					</tr>
					<tr render-if="indicator.code == '60621009'">
						<td>{indicator.time}</td>
						<td>{indicator.name}</td>
						<td>
							{indicator.value} {indicator.unit}/m<sup>2</sup>
						</td>
						<td>
							<span render-if="indicator.qualifier != ''">
								Vanusegrupp {indicator.qualifier}<br/>
							</span>
							{indicator.text}
						</td>
					</tr>
				</tbody>
			</table>
			<!-- Funktsioonide hindamine -->
			<table render-if="data.functionGroupList.length > 0" class="white-table">
				<thead>
					<tr class="sub-header blue-text">
						<td colspan="4"> Funktsioonide hindamine </td>
					</tr>
					<tr>
						<th class="fn time">Kuupäev</th>
						<th class="fn name">Funktsioonide hindamine</th>
						<th class="fn text">Hinnangu kirjeldus</th>
						<th>Abivahend(-id)</th>
					</tr>
				</thead>
				<tbody render-each="group in data.functionGroupList">
					<tr>
						<td>{group.time}</td>
						<td colspan="3" style="padding:0">
							<table class="inline-table">
								<tbody render-each="fn in group.functionList">
									<tr>
										<td class="fn name">{fn.name}</td>
										<td class="fn text">{fn.text}</td>
										<td>
											<div render-each="supply in fn.supplyList">
												<span render-if="supply.code != ''">{supply.code} - {supply.name}: </span><span>{supply.text}</span>
											</div>
										</td>
									</tr>
								</tbody>
							</table>
						</td>
					</tr>
				</tbody>
			</table>
		</div>
	</xsl:template>
	
	<xsl:template name="Print">
		<div id="side-bar" class="hide-in-print">
			<div id="menu-list-container">
				<ul id="menu-list" render-each="menu in Menu.data.menuList">
					<li>
						<a render-attr="href: '#part-' + menu.id">
							<div class="icon-container"/>
							<span class="menu-text">{menu.name}</span>
						</a>
					</li>
				</ul>
			</div>
			<div id="side-bar-footer">
				<img class="print-options-btn menu-image pointer-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi"/>
				<p class="menu-text">Print</p>
			</div>
		</div>
		<div id="print-select">
			<a href="#" class="print-close-btn">X</a>
			<table id="print-table">
				<tbody>
					<tr>
						<th>Milliseid andmeid soovid printida:</th>
					</tr>
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-all" value="All" checked="checked"/>
							<label for="print-all" class="nonselectable"/>
							Kõik
						</td>
					</tr>
				</tbody>
				<tbody render-each="menu in Menu.data.menuList">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" checked="checked" render-attr="id: 'print-' + menu.id, value: menu.name"/>
							<label class="nonselectable" render-attr="for: 'print-' + menu.id"/>
							{menu.name}
						</td>
					</tr>
				</tbody>
				<tr>
					<td class="table-text-center">
						<img class="print-btn pointer-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz7tajjzAAAJ40lEQVR42sSZf2wT1x3Av8/3w3dnx3ZwDCRhjRNIYEAJKwiYylTaP1qQoC1QUCkbY6DRdmvL6ChsbegqlWrqxCCDVa1QoRrSqioqG9Ooyti0jm0aRWKjTE1bGiBdO0ICIcSOY5/tu3v7vndnJxDbcZzQPeWbO9+9e9/Pfe/7vu973yOweRf8Pxtt/uGIrxFHp5LgH6nDzd24swD3p+FB/E08uPWjRIDSftxexO05RDwJFN7D/Yu4X7JWsUTQAMp3UNaBS5gNLhdwIUyI04eZkYFTP0JWAbUWgmVtRAGwzA/w2CGUN7BX78gJinYPDutFuB8TQXiSEqEMRLxngYlgb0kG3gFn1qQoDJSimAaKaW8NAwg1+6hp7sPzP6V7tsTGGJowmJVEFPdRQawEUcJnJIO9lWzoIcBZr70JHKGNtCMpviWmcZkaxpN09w8OjwE0t66CUK+AIG0AGUElBfiWw6J1XYINmnWNzKXEhs2yUxua30DG2gieQvC0bm/N9H68qc1odb0QtKuwdUmASNIfQVY2gIpzSy0D0HCraAiO8JLbcQ9xwMoZyYBnhJ3P9GXXsevZOJozLhtfVjahvj+Rp/eUlwDNlQRdknyCyspCPqDmxYEdWOYaWQuTEc6izE0I9jhsPDYuH98DqO9Oppc83RwcATQHVkTZfcySlVm2hT2jhy0K3taFem9n+hFcLSLkcZcAQZZ+YUjyXFAcV5AGwWJ7cLwbHprgBpk9ccgfcVlv9F5ImBR+eyUFR64k88MTaSBs4pUYW+ZKBF7FH+sLW5pdLEgrTdG9icPmAGZtAtVhmkcAxTKgP5GApK7nFHZOxT4zvCJsC6uwAm+0oOWZHqaP61YhLUjfJs/88qEClmbAgk9WlP0pGZ+KW80JzJqJYUs3THjl7H/gxOUoSHlmhoGR4r5J5bD+q9Xwj47rsLW+kits6UoOD84iDYZJtPZ+snXvcbrrqehN0PbsVhW1KSHI4ziwmBs405+5RELzgV4VBJ3md5CkYnAXaW67Dt2JJGxtrOXqWjqHA3dz6LRplqsKbcIz2250D+4WYsAUxSfsUCY7KxwpEBAJSNlFRcgjLuyDgltaUQkHO5Kw5/R5eKzaDY9UKsW5CvIwLnSTwCBL21b2e7XHIwT9Qh4e2MhYlg6f9FDsU6FIsL3OA301YTATcTDQvTbfpkDEsOCdq6n84IwDeVJGWvV76aN49GXb0s5dCRJOvsxKl9ctgEeMCQjhKjLideoG/Ls7Cg2yBXM0CnPKVeiKp/B6AosDLvAKpLC1GQ9yCZL82ICl7ZO1PWkrDB4HuEBbheFu6SQFLyNFJZenoyb86+8XcF6Z/DdOL5jiU+HgPdNhQVCFTWjofZ/rkM43mAPe06+HyfZX6+jLj1/k0LWh8hXtbF4MziVyBXU8vMhPQEU/TZlWcUk+rnQmWzQGjWkKBsJTHsfne13wK7T2NYPmtzbjQnDkXI5Hf+5iB92yfG/WLQo006KY16QzuRukrRGsfoPHGbSvp9OQxjS1YHOszTm5e+Ak1Ck02Oll7uVZRQdeGpKhsUyE+jL7vITH1tb44G7DxZ9AsQ0XR/C7KCiCbaBJXgWa6iVo7bfg9zgpe262RIYJ+ycssyELHUlbFUCcJD5H2zTJDd+qujENYBNpbrky6ndEvyzCPUEmADM9LnimLZ7jSdnLe9QwQk70QEub1D2QwA9t870EvozW6BUKRBKHMxM9EhaVCsVltmxn/JhSekuA2ZNLGWbBeYGcYnZx0WTRiHP/yJ+/Wgh7qPULONnRA7LgGjNYFoUaQ37YOKsGxILBn3OajqUBw7NkxC0nZue8SYLQAB/qBP4pBYtaCYtumBFByoZ3EVIw+qiimLahUX9Ik2NXY6bCYQq4iezGiWdgBNEECKtCNmcu9RYu6SZ81G9iFmoUfqdwjIScccc9KFR5lCsfxWIVRSwV/P/yoACrqz2jNvKxrjg0tZvAH2MRuhmnY2kKdX7tE+jsm16sMiOpox4N3m3vgnM9sWF88aZrEXCiR4HVU6vBSiUHmWLYzAvqy70fO9AWLKoZf3z/x5dX5HMP4riVYQ0oZnKsMw4no9YIfZxAZW8cHqy3+ORmv3XH0nnv3ambfOMrFcdtaLxgzYyaoy+83xb7tN/w5nrXjaQMEJB6fa0fFiYJNDrrjFrmG3bpz9U02eLmnRcqg5+o+NglDTRRhM54nnIHGrYhoMXWzgwftaMZZl/k+TcuLa4JtdoFlaFW+017NyRxdk/3ueF+XM5rvHJ2sJJexPE6ljCNVyVYhuPNCbhxebfg8Pmu3FZGWRIOfYi//utY2q72bGoMv3bgk445/TmKksejBCJ/aYWF1eV8jJkVPpg6zjuK+q795tMeifO4z57imSsR+HMcn1rAN6Q7vkMb350Vfm0gn2YUCD0j5H97Tf3E514/1zVlSHpaFoBTOOCptl7ug+sw+W0oLx3acqbOme4+2H0+Yt8FK1cEAjl82YQ1Uyd+hnyHBxY7Do0usuNg7Nn5DXsDkiv3+49WhoGyGqUKZNV26nRp3gGZRFRk74A4Hh+3LJCzL+P50fz6vbgbu9HSzEWMFNQGPAd2LpjyzSf+9um8Qi8DbKq6RRc8OjkAy9JkRKkps7JPoLi6CUCGCXGMa+edDWcnB7wHb6p7OGVYVi/ecSBOX9y47a8dvW+2XOyuygfdlzZ5OaDSLcAkhZTgHhSu6ym4njTy1/Wxz/La0OXvf62OlQ76c5R6naomqzXgq1H39oe33/X2+8+2RpK+nOC9VwF6rpYcPbL5hG8cQEVlTuAZASV6YuX8nwVV+aU8FSbH2iarF+uAHZuP3j936r2/O72qLZr0DgEPhGy5JV+OcOXzuWNHl805jBy7hqma2hMS0ikgTa8nw35ty3sr5h2ZHfRE4Bbl0LmAmT6ml+nHI8nhS708kjBrJ1k0iVR7le+dWDnv1w+Eg523HBzHXzU51MH0Mb38y1hx9WlqT2/2WSGZYBOzzyeLW44svaN5/6JprUFZSI05PI7HxmXjtyyZvZvpY3O9hG8uzsRkX69Ybc+tAt2x9q5rempL08m22YfOdVXHDVMcVWEdYTVRMNZNnXBp59frPwgq8h48emKUH4rsAjsIUrYQSF9Yp+GJR7riydX7zn5e23LhysS23rh3RPBsomHys3ry+M6nGmvax2tyCx59EyU+Rp/kBmoOHN75ukWfX4vLIyxGua/1WmzmO59dDZzqivouRBPapZiuxA1LiJuWqAkuQxNdJvqoXudT4gsm+KNLaip6b68oY8nPH1DeHbzS3YrviE55SrzhGyJ97mEWaO9AYS8Rt6Gw32yd1xzrJVAuo3yB0opyhrz0VkfmWyJ9cUMJWeKXFc7GsP1PgAEAR7e1JkBGtusAAAAASUVORK5CYII=" alt="prindi"/>
					</td>
				</tr>
			</table>
		</div>
	</xsl:template>
	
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
		<div id="print-version-all" class="data-block show-version hide-in-browser sub-data-block">
			<p>
				<xsl:for-each select="urn:setId">
					<b>Haigusjuhtumi nr <xsl:value-of select="@extension"/>. </b>
				</xsl:for-each>
				<xsl:value-of select="urn:code/@displayName"/> nr <xsl:value-of select="urn:id/@extension"/>
			</p>
			<hr/>
		</div>
	</xsl:template>

	<xsl:template name="Päis">
		<div id="header" class="data-block">
			<h1>{Header.data.name}</h1>
			<h2 class="code">{Header.data.id}</h2>
			<div render-each="warning in Header.data.warningList" style="margin-top:5px;color:red">
				<div render-if="warning.code == 'TLIN-004'">
					Patsient on osa andmeid tervishoiutöötajale sulgenud!
				</div>
				<div render-if="warning.code != 'TLIN-004'">{warning.text}</div>
			</div>
			<br/>
			<br/>
			<b render-if="Header.data.job != ''">Amet: </b>
			<span>{Header.data.job}</span>
			<br/>
			<a id="show-all-hidden-link" class="right hide-in-print">
				<b class="toggle-link">Näita kõiki andmeid</b>
			</a>
		</div>
	</xsl:template>
	
</xsl:stylesheet>
