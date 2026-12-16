<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:mif="urn:hl7-org:v3/mif" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:msxsl="urn:schemas-microsoft-com:xslt" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">
	<xsl:output method="html" version="4.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
	<xsl:key name="AnalysisKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:code" use="@code"/>
	<xsl:key name="ParamKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:entryRelationship/urn:observation[not(urn:code/@code = 'ANA')]/urn:code" use="@code"/>
	<xsl:key name="TimeKey" match="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']/urn:entry/urn:procedure/urn:effectiveTime" use="@value"/>
	<xsl:decimal-format name="kmi" decimal-separator="." grouping-separator=" "/>
	<xsl:variable name="documentVersion" select="substring(/urn:ClinicalDocument/urn:templateId/@extension,string-length(/urn:ClinicalDocument/urn:templateId/@extension),1)"/>
	<xsl:template name="root" match="/urn:ClinicalDocument">
		<xsl:call-template name="Epikriis"/>
	</xsl:template>
	<xsl:template name="Epikriis">
		<xsl:if test="system-property('xsl:vendor') = 'Microsoft'">
			<xsl:text disable-output-escaping="yes"><![CDATA[
          <!DOCTYPE html>
        ]]></xsl:text>
		</xsl:if>
		<html>
			<head>
				<title>Ambulatoorne epikriis</title>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
				<script type="text/javascript">
					<xsl:text disable-output-escaping="yes"><![CDATA[
					/*! jQuery v@1.8.0 jquery.com | jquery.org/license */
						(function(a,b){function G(a){var b=F[a]={};return p.each(a.split(s),function(a,c){b[c]=!0}),b}function J(a,c,d){if(d===b&&a.nodeType===1){var e="data-"+c.replace(I,"-$1").toLowerCase();d=a.getAttribute(e);if(typeof d=="string"){try{d=d==="true"?!0:d==="false"?!1:d==="null"?null:+d+""===d?+d:H.test(d)?p.parseJSON(d):d}catch(f){}p.data(a,c,d)}else d=b}return d}function K(a){var b;for(b in a){if(b==="data"&&p.isEmptyObject(a[b]))continue;if(b!=="toJSON")return!1}return!0}function ba(){return!1}function bb(){return!0}function bh(a){return!a||!a.parentNode||a.parentNode.nodeType===11}function bi(a,b){do a=a[b];while(a&&a.nodeType!==1);return a}function bj(a,b,c){b=b||0;if(p.isFunction(b))return p.grep(a,function(a,d){var e=!!b.call(a,d,a);return e===c});if(b.nodeType)return p.grep(a,function(a,d){return a===b===c});if(typeof b=="string"){var d=p.grep(a,function(a){return a.nodeType===1});if(be.test(b))return p.filter(b,d,!c);b=p.filter(b,d)}return p.grep(a,function(a,d){return p.inArray(a,b)>=0===c})}function bk(a){var b=bl.split("|"),c=a.createDocumentFragment();if(c.createElement)while(b.length)c.createElement(b.pop());return c}function bC(a,b){return a.getElementsByTagName(b)[0]||a.appendChild(a.ownerDocument.createElement(b))}function bD(a,b){if(b.nodeType!==1||!p.hasData(a))return;var c,d,e,f=p._data(a),g=p._data(b,f),h=f.events;if(h){delete g.handle,g.events={};for(c in h)for(d=0,e=h[c].length;d<e;d++)p.event.add(b,c,h[c][d])}g.data&&(g.data=p.extend({},g.data))}function bE(a,b){var c;if(b.nodeType!==1)return;b.clearAttributes&&b.clearAttributes(),b.mergeAttributes&&b.mergeAttributes(a),c=b.nodeName.toLowerCase(),c==="object"?(b.parentNode&&(b.outerHTML=a.outerHTML),p.support.html5Clone&&a.innerHTML&&!p.trim(b.innerHTML)&&(b.innerHTML=a.innerHTML)):c==="input"&&bv.test(a.type)?(b.defaultChecked=b.checked=a.checked,b.value!==a.value&&(b.value=a.value)):c==="option"?b.selected=a.defaultSelected:c==="input"||c==="textarea"?b.defaultValue=a.defaultValue:c==="script"&&b.text!==a.text&&(b.text=a.text),b.removeAttribute(p.expando)}function bF(a){return typeof a.getElementsByTagName!="undefined"?a.getElementsByTagName("*"):typeof a.querySelectorAll!="undefined"?a.querySelectorAll("*"):[]}function bG(a){bv.test(a.type)&&(a.defaultChecked=a.checked)}function bX(a,b){if(b in a)return b;var c=b.charAt(0).toUpperCase()+b.slice(1),d=b,e=bV.length;while(e--){b=bV[e]+c;if(b in a)return b}return d}function bY(a,b){return a=b||a,p.css(a,"display")==="none"||!p.contains(a.ownerDocument,a)}function bZ(a,b){var c,d,e=[],f=0,g=a.length;for(;f<g;f++){c=a[f];if(!c.style)continue;e[f]=p._data(c,"olddisplay"),b?(!e[f]&&c.style.display==="none"&&(c.style.display=""),c.style.display===""&&bY(c)&&(e[f]=p._data(c,"olddisplay",cb(c.nodeName)))):(d=bH(c,"display"),!e[f]&&d!=="none"&&p._data(c,"olddisplay",d))}for(f=0;f<g;f++){c=a[f];if(!c.style)continue;if(!b||c.style.display==="none"||c.style.display==="")c.style.display=b?e[f]||"":"none"}return a}function b$(a,b,c){var d=bO.exec(b);return d?Math.max(0,d[1]-(c||0))+(d[2]||"px"):b}function b_(a,b,c,d){var e=c===(d?"border":"content")?4:b==="width"?1:0,f=0;for(;e<4;e+=2)c==="margin"&&(f+=p.css(a,c+bU[e],!0)),d?(c==="content"&&(f-=parseFloat(bH(a,"padding"+bU[e]))||0),c!=="margin"&&(f-=parseFloat(bH(a,"border"+bU[e]+"Width"))||0)):(f+=parseFloat(bH(a,"padding"+bU[e]))||0,c!=="padding"&&(f+=parseFloat(bH(a,"border"+bU[e]+"Width"))||0));return f}function ca(a,b,c){var d=b==="width"?a.offsetWidth:a.offsetHeight,e=!0,f=p.support.boxSizing&&p.css(a,"boxSizing")==="border-box";if(d<=0){d=bH(a,b);if(d<0||d==null)d=a.style[b];if(bP.test(d))return d;e=f&&(p.support.boxSizingReliable||d===a.style[b]),d=parseFloat(d)||0}return d+b_(a,b,c||(f?"border":"content"),e)+"px"}function cb(a){if(bR[a])return bR[a];var b=p("<"+a+">").appendTo(e.body),c=b.css("display");b.remove();if(c==="none"||c===""){bI=e.body.appendChild(bI||p.extend(e.createElement("iframe"),{frameBorder:0,width:0,height:0}));if(!bJ||!bI.createElement)bJ=(bI.contentWindow||bI.contentDocument).document,bJ.write("<!doctype html><html><body>"),bJ.close();b=bJ.body.appendChild(bJ.createElement(a)),c=bH(b,"display"),e.body.removeChild(bI)}return bR[a]=c,c}function ch(a,b,c,d){var e;if(p.isArray(b))p.each(b,function(b,e){c||cd.test(a)?d(a,e):ch(a+"["+(typeof e=="object"?b:"")+"]",e,c,d)});else if(!c&&p.type(b)==="object")for(e in b)ch(a+"["+e+"]",b[e],c,d);else d(a,b)}function cy(a){return function(b,c){typeof b!="string"&&(c=b,b="*");var d,e,f,g=b.toLowerCase().split(s),h=0,i=g.length;if(p.isFunction(c))for(;h<i;h++)d=g[h],f=/^\+/.test(d),f&&(d=d.substr(1)||"*"),e=a[d]=a[d]||[],e[f?"unshift":"push"](c)}}function cz(a,c,d,e,f,g){f=f||c.dataTypes[0],g=g||{},g[f]=!0;var h,i=a[f],j=0,k=i?i.length:0,l=a===cu;for(;j<k&&(l||!h);j++)h=i[j](c,d,e),typeof h=="string"&&(!l||g[h]?h=b:(c.dataTypes.unshift(h),h=cz(a,c,d,e,h,g)));return(l||!h)&&!g["*"]&&(h=cz(a,c,d,e,"*",g)),h}function cA(a,c){var d,e,f=p.ajaxSettings.flatOptions||{};for(d in c)c[d]!==b&&((f[d]?a:e||(e={}))[d]=c[d]);e&&p.extend(!0,a,e)}function cB(a,c,d){var e,f,g,h,i=a.contents,j=a.dataTypes,k=a.responseFields;for(f in k)f in d&&(c[k[f]]=d[f]);while(j[0]==="*")j.shift(),e===b&&(e=a.mimeType||c.getResponseHeader("content-type"));if(e)for(f in i)if(i[f]&&i[f].test(e)){j.unshift(f);break}if(j[0]in d)g=j[0];else{for(f in d){if(!j[0]||a.converters[f+" "+j[0]]){g=f;break}h||(h=f)}g=g||h}if(g)return g!==j[0]&&j.unshift(g),d[g]}function cC(a,b){var c,d,e,f,g=a.dataTypes.slice(),h=g[0],i={},j=0;a.dataFilter&&(b=a.dataFilter(b,a.dataType));if(g[1])for(c in a.converters)i[c.toLowerCase()]=a.converters[c];for(;e=g[++j];)if(e!=="*"){if(h!=="*"&&h!==e){c=i[h+" "+e]||i["* "+e];if(!c)for(d in i){f=d.split(" ");if(f[1]===e){c=i[h+" "+f[0]]||i["* "+f[0]];if(c){c===!0?c=i[d]:i[d]!==!0&&(e=f[0],g.splice(j--,0,e));break}}}if(c!==!0)if(c&&a["throws"])b=c(b);else try{b=c(b)}catch(k){return{state:"parsererror",error:c?k:"No conversion from "+h+" to "+e}}}h=e}return{state:"success",data:b}}function cK(){try{return new a.XMLHttpRequest}catch(b){}}function cL(){try{return new a.ActiveXObject("Microsoft.XMLHTTP")}catch(b){}}function cT(){return setTimeout(function(){cM=b},0),cM=p.now()}function cU(a,b){p.each(b,function(b,c){var d=(cS[b]||[]).concat(cS["*"]),e=0,f=d.length;for(;e<f;e++)if(d[e].call(a,b,c))return})}function cV(a,b,c){var d,e=0,f=0,g=cR.length,h=p.Deferred().always(function(){delete i.elem}),i=function(){var b=cM||cT(),c=Math.max(0,j.startTime+j.duration-b),d=1-(c/j.duration||0),e=0,f=j.tweens.length;for(;e<f;e++)j.tweens[e].run(d);return h.notifyWith(a,[j,d,c]),d<1&&f?c:(h.resolveWith(a,[j]),!1)},j=h.promise({elem:a,props:p.extend({},b),opts:p.extend(!0,{specialEasing:{}},c),originalProperties:b,originalOptions:c,startTime:cM||cT(),duration:c.duration,tweens:[],createTween:function(b,c,d){var e=p.Tween(a,j.opts,b,c,j.opts.specialEasing[b]||j.opts.easing);return j.tweens.push(e),e},stop:function(b){var c=0,d=b?j.tweens.length:0;for(;c<d;c++)j.tweens[c].run(1);return b?h.resolveWith(a,[j,b]):h.rejectWith(a,[j,b]),this}}),k=j.props;cW(k,j.opts.specialEasing);for(;e<g;e++){d=cR[e].call(j,a,k,j.opts);if(d)return d}return cU(j,k),p.isFunction(j.opts.start)&&j.opts.start.call(a,j),p.fx.timer(p.extend(i,{anim:j,queue:j.opts.queue,elem:a})),j.progress(j.opts.progress).done(j.opts.done,j.opts.complete).fail(j.opts.fail).always(j.opts.always)}function cW(a,b){var c,d,e,f,g;for(c in a){d=p.camelCase(c),e=b[d],f=a[c],p.isArray(f)&&(e=f[1],f=a[c]=f[0]),c!==d&&(a[d]=f,delete a[c]),g=p.cssHooks[d];if(g&&"expand"in g){f=g.expand(f),delete a[d];for(c in f)c in a||(a[c]=f[c],b[c]=e)}else b[d]=e}}function cX(a,b,c){var d,e,f,g,h,i,j,k,l=this,m=a.style,n={},o=[],q=a.nodeType&&bY(a);c.queue||(j=p._queueHooks(a,"fx"),j.unqueued==null&&(j.unqueued=0,k=j.empty.fire,j.empty.fire=function(){j.unqueued||k()}),j.unqueued++,l.always(function(){l.always(function(){j.unqueued--,p.queue(a,"fx").length||j.empty.fire()})})),a.nodeType===1&&("height"in b||"width"in b)&&(c.overflow=[m.overflow,m.overflowX,m.overflowY],p.css(a,"display")==="inline"&&p.css(a,"float")==="none"&&(!p.support.inlineBlockNeedsLayout||cb(a.nodeName)==="inline"?m.display="inline-block":m.zoom=1)),c.overflow&&(m.overflow="hidden",p.support.shrinkWrapBlocks||l.done(function(){m.overflow=c.overflow[0],m.overflowX=c.overflow[1],m.overflowY=c.overflow[2]}));for(d in b){f=b[d];if(cO.exec(f)){delete b[d];if(f===(q?"hide":"show"))continue;o.push(d)}}g=o.length;if(g){h=p._data(a,"fxshow")||p._data(a,"fxshow",{}),q?p(a).show():l.done(function(){p(a).hide()}),l.done(function(){var b;p.removeData(a,"fxshow",!0);for(b in n)p.style(a,b,n[b])});for(d=0;d<g;d++)e=o[d],i=l.createTween(e,q?h[e]:0),n[e]=h[e]||p.style(a,e),e in h||(h[e]=i.start,q&&(i.end=i.start,i.start=e==="width"||e==="height"?1:0))}}function cY(a,b,c,d,e){return new cY.prototype.init(a,b,c,d,e)}function cZ(a,b){var c,d={height:a},e=0;for(;e<4;e+=2-b)c=bU[e],d["margin"+c]=d["padding"+c]=a;return b&&(d.opacity=d.width=a),d}function c_(a){return p.isWindow(a)?a:a.nodeType===9?a.defaultView||a.parentWindow:!1}var c,d,e=a.document,f=a.location,g=a.navigator,h=a.jQuery,i=a.$,j=Array.prototype.push,k=Array.prototype.slice,l=Array.prototype.indexOf,m=Object.prototype.toString,n=Object.prototype.hasOwnProperty,o=String.prototype.trim,p=function(a,b){return new p.fn.init(a,b,c)},q=/[\-+]?(?:\d*\.|)\d+(?:[eE][\-+]?\d+|)/.source,r=/\S/,s=/\s+/,t=r.test("? ")?/^[\s\xA0]+|[\s\xA0]+$/g:/^\s+|\s+$/g,u=/^(?:[^#<]*(<[\w\W]+>)[^>]*$|#([\w\-]*)$)/,v=/^<(\w+)\s*\/?>(?:<\/\1>|)$/,w=/^[\],:{}\s]*$/,x=/(?:^|:|,)(?:\s*\[)+/g,y=/\\(?:["\\\/bfnrt]|u[\da-fA-F]{4})/g,z=/"[^"\\\r\n]*"|true|false|null|-?(?:\d\d*\.|)\d+(?:[eE][\-+]?\d+|)/g,A=/^-ms-/,B=/-([\da-z])/gi,C=function(a,b){return(b+"").toUpperCase()},D=function(){e.addEventListener?(e.removeEventListener("DOMContentLoaded",D,!1),p.ready()):e.readyState==="complete"&&(e.detachEvent("onreadystatechange",D),p.ready())},E={};p.fn=p.prototype={constructor:p,init:function(a,c,d){var f,g,h,i;if(!a)return this;if(a.nodeType)return this.context=this[0]=a,this.length=1,this;if(typeof a=="string"){a.charAt(0)==="<"&&a.charAt(a.length-1)===">"&&a.length>=3?f=[null,a,null]:f=u.exec(a);if(f&&(f[1]||!c)){if(f[1])return c=c instanceof p?c[0]:c,i=c&&c.nodeType?c.ownerDocument||c:e,a=p.parseHTML(f[1],i,!0),v.test(f[1])&&p.isPlainObject(c)&&this.attr.call(a,c,!0),p.merge(this,a);g=e.getElementById(f[2]);if(g&&g.parentNode){if(g.id!==f[2])return d.find(a);this.length=1,this[0]=g}return this.context=e,this.selector=a,this}return!c||c.jquery?(c||d).find(a):this.constructor(c).find(a)}return p.isFunction(a)?d.ready(a):(a.selector!==b&&(this.selector=a.selector,this.context=a.context),p.makeArray(a,this))},selector:"",jquery:"1.8.0",length:0,size:function(){return this.length},toArray:function(){return k.call(this)},get:function(a){return a==null?this.toArray():a<0?this[this.length+a]:this[a]},pushStack:function(a,b,c){var d=p.merge(this.constructor(),a);return d.prevObject=this,d.context=this.context,b==="find"?d.selector=this.selector+(this.selector?" ":"")+c:b&&(d.selector=this.selector+"."+b+"("+c+")"),d},each:function(a,b){return p.each(this,a,b)},ready:function(a){return p.ready.promise().done(a),this},eq:function(a){return a=+a,a===-1?this.slice(a):this.slice(a,a+1)},first:function(){return this.eq(0)},last:function(){return this.eq(-1)},slice:function(){return this.pushStack(k.apply(this,arguments),"slice",k.call(arguments).join(","))},map:function(a){return this.pushStack(p.map(this,function(b,c){return a.call(b,c,b)}))},end:function(){return this.prevObject||this.constructor(null)},push:j,sort:[].sort,splice:[].splice},p.fn.init.prototype=p.fn,p.extend=p.fn.extend=function(){var a,c,d,e,f,g,h=arguments[0]||{},i=1,j=arguments.length,k=!1;typeof h=="boolean"&&(k=h,h=arguments[1]||{},i=2),typeof h!="object"&&!p.isFunction(h)&&(h={}),j===i&&(h=this,--i);for(;i<j;i++)if((a=arguments[i])!=null)for(c in a){d=h[c],e=a[c];if(h===e)continue;k&&e&&(p.isPlainObject(e)||(f=p.isArray(e)))?(f?(f=!1,g=d&&p.isArray(d)?d:[]):g=d&&p.isPlainObject(d)?d:{},h[c]=p.extend(k,g,e)):e!==b&&(h[c]=e)}return h},p.extend({noConflict:function(b){return a.$===p&&(a.$=i),b&&a.jQuery===p&&(a.jQuery=h),p},isReady:!1,readyWait:1,holdReady:function(a){a?p.readyWait++:p.ready(!0)},ready:function(a){if(a===!0?--p.readyWait:p.isReady)return;if(!e.body)return setTimeout(p.ready,1);p.isReady=!0;if(a!==!0&&--p.readyWait>0)return;d.resolveWith(e,[p]),p.fn.trigger&&p(e).trigger("ready").off("ready")},isFunction:function(a){return p.type(a)==="function"},isArray:Array.isArray||function(a){return p.type(a)==="array"},isWindow:function(a){return a!=null&&a==a.window},isNumeric:function(a){return!isNaN(parseFloat(a))&&isFinite(a)},type:function(a){return a==null?String(a):E[m.call(a)]||"object"},isPlainObject:function(a){if(!a||p.type(a)!=="object"||a.nodeType||p.isWindow(a))return!1;try{if(a.constructor&&!n.call(a,"constructor")&&!n.call(a.constructor.prototype,"isPrototypeOf"))return!1}catch(c){return!1}var d;for(d in a);return d===b||n.call(a,d)},isEmptyObject:function(a){var b;for(b in a)return!1;return!0},error:function(a){throw new Error(a)},parseHTML:function(a,b,c){var d;return!a||typeof a!="string"?null:(typeof b=="boolean"&&(c=b,b=0),b=b||e,(d=v.exec(a))?[b.createElement(d[1])]:(d=p.buildFragment([a],b,c?null:[]),p.merge([],(d.cacheable?p.clone(d.fragment):d.fragment).childNodes)))},parseJSON:function(b){if(!b||typeof b!="string")return null;b=p.trim(b);if(a.JSON&&a.JSON.parse)return a.JSON.parse(b);if(w.test(b.replace(y,"@").replace(z,"]").replace(x,"")))return(new Function("return "+b))();p.error("Invalid JSON: "+b)},parseXML:function(c){var d,e;if(!c||typeof c!="string")return null;try{a.DOMParser?(e=new DOMParser,d=e.parseFromString(c,"text/xml")):(d=new ActiveXObject("Microsoft.XMLDOM"),d.async="false",d.loadXML(c))}catch(f){d=b}return(!d||!d.documentElement||d.getElementsByTagName("parsererror").length)&&p.error("Invalid XML: "+c),d},noop:function(){},globalEval:function(b){b&&r.test(b)&&(a.execScript||function(b){a.eval.call(a,b)})(b)},camelCase:function(a){return a.replace(A,"ms-").replace(B,C)},nodeName:function(a,b){return a.nodeName&&a.nodeName.toUpperCase()===b.toUpperCase()},each:function(a,c,d){var e,f=0,g=a.length,h=g===b||p.isFunction(a);if(d){if(h){for(e in a)if(c.apply(a[e],d)===!1)break}else for(;f<g;)if(c.apply(a[f++],d)===!1)break}else if(h){for(e in a)if(c.call(a[e],e,a[e])===!1)break}else for(;f<g;)if(c.call(a[f],f,a[f++])===!1)break;return a},trim:o?function(a){return a==null?"":o.call(a)}:function(a){return a==null?"":a.toString().replace(t,"")},makeArray:function(a,b){var c,d=b||[];return a!=null&&(c=p.type(a),a.length==null||c==="string"||c==="function"||c==="regexp"||p.isWindow(a)?j.call(d,a):p.merge(d,a)),d},inArray:function(a,b,c){var d;if(b){if(l)return l.call(b,a,c);d=b.length,c=c?c<0?Math.max(0,d+c):c:0;for(;c<d;c++)if(c in b&&b[c]===a)return c}return-1},merge:function(a,c){var d=c.length,e=a.length,f=0;if(typeof d=="number")for(;f<d;f++)a[e++]=c[f];else while(c[f]!==b)a[e++]=c[f++];return a.length=e,a},grep:function(a,b,c){var d,e=[],f=0,g=a.length;c=!!c;for(;f<g;f++)d=!!b(a[f],f),c!==d&&e.push(a[f]);return e},map:function(a,c,d){var e,f,g=[],h=0,i=a.length,j=a instanceof p||i!==b&&typeof i=="number"&&(i>0&&a[0]&&a[i-1]||i===0||p.isArray(a));if(j)for(;h<i;h++)e=c(a[h],h,d),e!=null&&(g[g.length]=e);else for(f in a)e=c(a[f],f,d),e!=null&&(g[g.length]=e);return g.concat.apply([],g)},guid:1,proxy:function(a,c){var d,e,f;return typeof c=="string"&&(d=a[c],c=a,a=d),p.isFunction(a)?(e=k.call(arguments,2),f=function(){return a.apply(c,e.concat(k.call(arguments)))},f.guid=a.guid=a.guid||f.guid||p.guid++,f):b},access:function(a,c,d,e,f,g,h){var i,j=d==null,k=0,l=a.length;if(d&&typeof d=="object"){for(k in d)p.access(a,c,k,d[k],1,g,e);f=1}else if(e!==b){i=h===b&&p.isFunction(e),j&&(i?(i=c,c=function(a,b,c){return i.call(p(a),c)}):(c.call(a,e),c=null));if(c)for(;k<l;k++)c(a[k],d,i?e.call(a[k],k,c(a[k],d)):e,h);f=1}return f?a:j?c.call(a):l?c(a[0],d):g},now:function(){return(new Date).getTime()}}),p.ready.promise=function(b){if(!d){d=p.Deferred();if(e.readyState==="complete"||e.readyState!=="loading"&&e.addEventListener)setTimeout(p.ready,1);else if(e.addEventListener)e.addEventListener("DOMContentLoaded",D,!1),a.addEventListener("load",p.ready,!1);else{e.attachEvent("onreadystatechange",D),a.attachEvent("onload",p.ready);var c=!1;try{c=a.frameElement==null&&e.documentElement}catch(f){}c&&c.doScroll&&function g(){if(!p.isReady){try{c.doScroll("left")}catch(a){return setTimeout(g,50)}p.ready()}}()}}return d.promise(b)},p.each("Boolean Number String Function Array Date RegExp Object".split(" "),function(a,b){E["[object "+b+"]"]=b.toLowerCase()}),c=p(e);var F={};p.Callbacks=function(a){a=typeof a=="string"?F[a]||G(a):p.extend({},a);var c,d,e,f,g,h,i=[],j=!a.once&&[],k=function(b){c=a.memory&&b,d=!0,h=f||0,f=0,g=i.length,e=!0;for(;i&&h<g;h++)if(i[h].apply(b[0],b[1])===!1&&a.stopOnFalse){c=!1;break}e=!1,i&&(j?j.length&&k(j.shift()):c?i=[]:l.disable())},l={add:function(){if(i){var b=i.length;(function d(b){p.each(b,function(b,c){p.isFunction(c)&&(!a.unique||!l.has(c))?i.push(c):c&&c.length&&d(c)})})(arguments),e?g=i.length:c&&(f=b,k(c))}return this},remove:function(){return i&&p.each(arguments,function(a,b){var c;while((c=p.inArray(b,i,c))>-1)i.splice(c,1),e&&(c<=g&&g--,c<=h&&h--)}),this},has:function(a){return p.inArray(a,i)>-1},empty:function(){return i=[],this},disable:function(){return i=j=c=b,this},disabled:function(){return!i},lock:function(){return j=b,c||l.disable(),this},locked:function(){return!j},fireWith:function(a,b){return b=b||[],b=[a,b.slice?b.slice():b],i&&(!d||j)&&(e?j.push(b):k(b)),this},fire:function(){return l.fireWith(this,arguments),this},fired:function(){return!!d}};return l},p.extend({Deferred:function(a){var b=[["resolve","done",p.Callbacks("once memory"),"resolved"],["reject","fail",p.Callbacks("once memory"),"rejected"],["notify","progress",p.Callbacks("memory")]],c="pending",d={state:function(){return c},always:function(){return e.done(arguments).fail(arguments),this},then:function(){var a=arguments;return p.Deferred(function(c){p.each(b,function(b,d){var f=d[0],g=a[b];e[d[1]](p.isFunction(g)?function(){var a=g.apply(this,arguments);a&&p.isFunction(a.promise)?a.promise().done(c.resolve).fail(c.reject).progress(c.notify):c[f+"With"](this===e?c:this,[a])}:c[f])}),a=null}).promise()},promise:function(a){return typeof a=="object"?p.extend(a,d):d}},e={};return d.pipe=d.then,p.each(b,function(a,f){var g=f[2],h=f[3];d[f[1]]=g.add,h&&g.add(function(){c=h},b[a^1][2].disable,b[2][2].lock),e[f[0]]=g.fire,e[f[0]+"With"]=g.fireWith}),d.promise(e),a&&a.call(e,e),e},when:function(a){var b=0,c=k.call(arguments),d=c.length,e=d!==1||a&&p.isFunction(a.promise)?d:0,f=e===1?a:p.Deferred(),g=function(a,b,c){return function(d){b[a]=this,c[a]=arguments.length>1?k.call(arguments):d,c===h?f.notifyWith(b,c):--e||f.resolveWith(b,c)}},h,i,j;if(d>1){h=new Array(d),i=new Array(d),j=new Array(d);for(;b<d;b++)c[b]&&p.isFunction(c[b].promise)?c[b].promise().done(g(b,j,c)).fail(f.reject).progress(g(b,i,h)):--e}return e||f.resolveWith(j,c),f.promise()}}),p.support=function(){var b,c,d,f,g,h,i,j,k,l,m,n=e.createElement("div");n.setAttribute("className","t"),n.innerHTML="  <link/><table></table><a href='/a'>a</a><input type='checkbox'/>",c=n.getElementsByTagName("*"),d=n.getElementsByTagName("a")[0],d.style.cssText="top:1px;float:left;opacity:.5";if(!c||!c.length||!d)return{};f=e.createElement("select"),g=f.appendChild(e.createElement("option")),h=n.getElementsByTagName("input")[0],b={leadingWhitespace:n.firstChild.nodeType===3,tbody:!n.getElementsByTagName("tbody").length,htmlSerialize:!!n.getElementsByTagName("link").length,style:/top/.test(d.getAttribute("style")),hrefNormalized:d.getAttribute("href")==="/a",opacity:/^0.5/.test(d.style.opacity),cssFloat:!!d.style.cssFloat,checkOn:h.value==="on",optSelected:g.selected,getSetAttribute:n.className!=="t",enctype:!!e.createElement("form").enctype,html5Clone:e.createElement("nav").cloneNode(!0).outerHTML!=="<:nav></:nav>",boxModel:e.compatMode==="CSS1Compat",submitBubbles:!0,changeBubbles:!0,focusinBubbles:!1,deleteExpando:!0,noCloneEvent:!0,inlineBlockNeedsLayout:!1,shrinkWrapBlocks:!1,reliableMarginRight:!0,boxSizingReliable:!0,pixelPosition:!1},h.checked=!0,b.noCloneChecked=h.cloneNode(!0).checked,f.disabled=!0,b.optDisabled=!g.disabled;try{delete n.test}catch(o){b.deleteExpando=!1}!n.addEventListener&&n.attachEvent&&n.fireEvent&&(n.attachEvent("onclick",m=function(){b.noCloneEvent=!1}),n.cloneNode(!0).fireEvent("onclick"),n.detachEvent("onclick",m)),h=e.createElement("input"),h.value="t",h.setAttribute("type","radio"),b.radioValue=h.value==="t",h.setAttribute("checked","checked"),h.setAttribute("name","t"),n.appendChild(h),i=e.createDocumentFragment(),i.appendChild(n.lastChild),b.checkClone=i.cloneNode(!0).cloneNode(!0).lastChild.checked,b.appendChecked=h.checked,i.removeChild(h),i.appendChild(n);if(n.attachEvent)for(k in{submit:!0,change:!0,focusin:!0})j="on"+k,l=j in n,l||(n.setAttribute(j,"return;"),l=typeof n[j]=="function"),b[k+"Bubbles"]=l;return p(function(){var c,d,f,g,h="padding:0;margin:0;border:0;display:block;overflow:hidden;",i=e.getElementsByTagName("body")[0];if(!i)return;c=e.createElement("div"),c.style.cssText="visibility:hidden;border:0;width:0;height:0;position:static;top:0;margin-top:1px",i.insertBefore(c,i.firstChild),d=e.createElement("div"),c.appendChild(d),d.innerHTML="<table><tr><td></td><td>t</td></tr></table>",f=d.getElementsByTagName("td"),f[0].style.cssText="padding:0;margin:0;border:0;display:none",l=f[0].offsetHeight===0,f[0].style.display="",f[1].style.display="none",b.reliableHiddenOffsets=l&&f[0].offsetHeight===0,d.innerHTML="",d.style.cssText="box-sizing:border-box;-moz-box-sizing:border-box;-webkit-box-sizing:border-box;padding:1px;border:1px;display:block;width:4px;margin-top:1%;position:absolute;top:1%;",b.boxSizing=d.offsetWidth===4,b.doesNotIncludeMarginInBodyOffset=i.offsetTop!==1,a.getComputedStyle&&(b.pixelPosition=(a.getComputedStyle(d,null)||{}).top!=="1%",b.boxSizingReliable=(a.getComputedStyle(d,null)||{width:"4px"}).width==="4px",g=e.createElement("div"),g.style.cssText=d.style.cssText=h,g.style.marginRight=g.style.width="0",d.style.width="1px",d.appendChild(g),b.reliableMarginRight=!parseFloat((a.getComputedStyle(g,null)||{}).marginRight)),typeof d.style.zoom!="undefined"&&(d.innerHTML="",d.style.cssText=h+"width:1px;padding:1px;display:inline;zoom:1",b.inlineBlockNeedsLayout=d.offsetWidth===3,d.style.display="block",d.style.overflow="visible",d.innerHTML="<div></div>",d.firstChild.style.width="5px",b.shrinkWrapBlocks=d.offsetWidth!==3,c.style.zoom=1),i.removeChild(c),c=d=f=g=null}),i.removeChild(n),c=d=f=g=h=i=n=null,b}();var H=/^(?:\{.*\}|\[.*\])$/,I=/([A-Z])/g;p.extend({cache:{},deletedIds:[],uuid:0,expando:"jQuery"+(p.fn.jquery+Math.random()).replace(/\D/g,""),noData:{embed:!0,object:"clsid:D27CDB6E-AE6D-11cf-96B8-444553540000",applet:!0},hasData:function(a){return a=a.nodeType?p.cache[a[p.expando]]:a[p.expando],!!a&&!K(a)},data:function(a,c,d,e){if(!p.acceptData(a))return;var f,g,h=p.expando,i=typeof c=="string",j=a.nodeType,k=j?p.cache:a,l=j?a[h]:a[h]&&h;if((!l||!k[l]||!e&&!k[l].data)&&i&&d===b)return;l||(j?a[h]=l=p.deletedIds.pop()||++p.uuid:l=h),k[l]||(k[l]={},j||(k[l].toJSON=p.noop));if(typeof c=="object"||typeof c=="function")e?k[l]=p.extend(k[l],c):k[l].data=p.extend(k[l].data,c);return f=k[l],e||(f.data||(f.data={}),f=f.data),d!==b&&(f[p.camelCase(c)]=d),i?(g=f[c],g==null&&(g=f[p.camelCase(c)])):g=f,g},removeData:function(a,b,c){if(!p.acceptData(a))return;var d,e,f,g=a.nodeType,h=g?p.cache:a,i=g?a[p.expando]:p.expando;if(!h[i])return;if(b){d=c?h[i]:h[i].data;if(d){p.isArray(b)||(b in d?b=[b]:(b=p.camelCase(b),b in d?b=[b]:b=b.split(" ")));for(e=0,f=b.length;e<f;e++)delete d[b[e]];if(!(c?K:p.isEmptyObject)(d))return}}if(!c){delete h[i].data;if(!K(h[i]))return}g?p.cleanData([a],!0):p.support.deleteExpando||h!=h.window?delete h[i]:h[i]=null},_data:function(a,b,c){return p.data(a,b,c,!0)},acceptData:function(a){var b=a.nodeName&&p.noData[a.nodeName.toLowerCase()];return!b||b!==!0&&a.getAttribute("classid")===b}}),p.fn.extend({data:function(a,c){var d,e,f,g,h,i=this[0],j=0,k=null;if(a===b){if(this.length){k=p.data(i);if(i.nodeType===1&&!p._data(i,"parsedAttrs")){f=i.attributes;for(h=f.length;j<h;j++)g=f[j].name,g.indexOf("data-")===0&&(g=p.camelCase(g.substring(5)),J(i,g,k[g]));p._data(i,"parsedAttrs",!0)}}return k}return typeof a=="object"?this.each(function(){p.data(this,a)}):(d=a.split(".",2),d[1]=d[1]?"."+d[1]:"",e=d[1]+"!",p.access(this,function(c){if(c===b)return k=this.triggerHandler("getData"+e,[d[0]]),k===b&&i&&(k=p.data(i,a),k=J(i,a,k)),k===b&&d[1]?this.data(d[0]):k;d[1]=c,this.each(function(){var b=p(this);b.triggerHandler("setData"+e,d),p.data(this,a,c),b.triggerHandler("changeData"+e,d)})},null,c,arguments.length>1,null,!1))},removeData:function(a){return this.each(function(){p.removeData(this,a)})}}),p.extend({queue:function(a,b,c){var d;if(a)return b=(b||"fx")+"queue",d=p._data(a,b),c&&(!d||p.isArray(c)?d=p._data(a,b,p.makeArray(c)):d.push(c)),d||[]},dequeue:function(a,b){b=b||"fx";var c=p.queue(a,b),d=c.shift(),e=p._queueHooks(a,b),f=function(){p.dequeue(a,b)};d==="inprogress"&&(d=c.shift()),d&&(b==="fx"&&c.unshift("inprogress"),delete e.stop,d.call(a,f,e)),!c.length&&e&&e.empty.fire()},_queueHooks:function(a,b){var c=b+"queueHooks";return p._data(a,c)||p._data(a,c,{empty:p.Callbacks("once memory").add(function(){p.removeData(a,b+"queue",!0),p.removeData(a,c,!0)})})}}),p.fn.extend({queue:function(a,c){var d=2;return typeof a!="string"&&(c=a,a="fx",d--),arguments.length<d?p.queue(this[0],a):c===b?this:this.each(function(){var b=p.queue(this,a,c);p._queueHooks(this,a),a==="fx"&&b[0]!=="inprogress"&&p.dequeue(this,a)})},dequeue:function(a){return this.each(function(){p.dequeue(this,a)})},delay:function(a,b){return a=p.fx?p.fx.speeds[a]||a:a,b=b||"fx",this.queue(b,function(b,c){var d=setTimeout(b,a);c.stop=function(){clearTimeout(d)}})},clearQueue:function(a){return this.queue(a||"fx",[])},promise:function(a,c){var d,e=1,f=p.Deferred(),g=this,h=this.length,i=function(){--e||f.resolveWith(g,[g])};typeof a!="string"&&(c=a,a=b),a=a||"fx";while(h--)(d=p._data(g[h],a+"queueHooks"))&&d.empty&&(e++,d.empty.add(i));return i(),f.promise(c)}});var L,M,N,O=/[\t\r\n]/g,P=/\r/g,Q=/^(?:button|input)$/i,R=/^(?:button|input|object|select|textarea)$/i,S=/^a(?:rea|)$/i,T=/^(?:autofocus|autoplay|async|checked|controls|defer|disabled|hidden|loop|multiple|open|readonly|required|scoped|selected)$/i,U=p.support.getSetAttribute;p.fn.extend({attr:function(a,b){return p.access(this,p.attr,a,b,arguments.length>1)},removeAttr:function(a){return this.each(function(){p.removeAttr(this,a)})},prop:function(a,b){return p.access(this,p.prop,a,b,arguments.length>1)},removeProp:function(a){return a=p.propFix[a]||a,this.each(function(){try{this[a]=b,delete this[a]}catch(c){}})},addClass:function(a){var b,c,d,e,f,g,h;if(p.isFunction(a))return this.each(function(b){p(this).addClass(a.call(this,b,this.className))});if(a&&typeof a=="string"){b=a.split(s);for(c=0,d=this.length;c<d;c++){e=this[c];if(e.nodeType===1)if(!e.className&&b.length===1)e.className=a;else{f=" "+e.className+" ";for(g=0,h=b.length;g<h;g++)~f.indexOf(" "+b[g]+" ")||(f+=b[g]+" ");e.className=p.trim(f)}}}return this},removeClass:function(a){var c,d,e,f,g,h,i;if(p.isFunction(a))return this.each(function(b){p(this).removeClass(a.call(this,b,this.className))});if(a&&typeof a=="string"||a===b){c=(a||"").split(s);for(h=0,i=this.length;h<i;h++){e=this[h];if(e.nodeType===1&&e.className){d=(" "+e.className+" ").replace(O," ");for(f=0,g=c.length;f<g;f++)while(d.indexOf(" "+c[f]+" ")>-1)d=d.replace(" "+c[f]+" "," ");e.className=a?p.trim(d):""}}}return this},toggleClass:function(a,b){var c=typeof a,d=typeof b=="boolean";return p.isFunction(a)?this.each(function(c){p(this).toggleClass(a.call(this,c,this.className,b),b)}):this.each(function(){if(c==="string"){var e,f=0,g=p(this),h=b,i=a.split(s);while(e=i[f++])h=d?h:!g.hasClass(e),g[h?"addClass":"removeClass"](e)}else if(c==="undefined"||c==="boolean")this.className&&p._data(this,"__className__",this.className),this.className=this.className||a===!1?"":p._data(this,"__className__")||""})},hasClass:function(a){var b=" "+a+" ",c=0,d=this.length;for(;c<d;c++)if(this[c].nodeType===1&&(" "+this[c].className+" ").replace(O," ").indexOf(b)>-1)return!0;return!1},val:function(a){var c,d,e,f=this[0];if(!arguments.length){if(f)return c=p.valHooks[f.type]||p.valHooks[f.nodeName.toLowerCase()],c&&"get"in c&&(d=c.get(f,"value"))!==b?d:(d=f.value,typeof d=="string"?d.replace(P,""):d==null?"":d);return}return e=p.isFunction(a),this.each(function(d){var f,g=p(this);if(this.nodeType!==1)return;e?f=a.call(this,d,g.val()):f=a,f==null?f="":typeof f=="number"?f+="":p.isArray(f)&&(f=p.map(f,function(a){return a==null?"":a+""})),c=p.valHooks[this.type]||p.valHooks[this.nodeName.toLowerCase()];if(!c||!("set"in c)||c.set(this,f,"value")===b)this.value=f})}}),p.extend({valHooks:{option:{get:function(a){var b=a.attributes.value;return!b||b.specified?a.value:a.text}},select:{get:function(a){var b,c,d,e,f=a.selectedIndex,g=[],h=a.options,i=a.type==="select-one";if(f<0)return null;c=i?f:0,d=i?f+1:h.length;for(;c<d;c++){e=h[c];if(e.selected&&(p.support.optDisabled?!e.disabled:e.getAttribute("disabled")===null)&&(!e.parentNode.disabled||!p.nodeName(e.parentNode,"optgroup"))){b=p(e).val();if(i)return b;g.push(b)}}return i&&!g.length&&h.length?p(h[f]).val():g},set:function(a,b){var c=p.makeArray(b);return p(a).find("option").each(function(){this.selected=p.inArray(p(this).val(),c)>=0}),c.length||(a.selectedIndex=-1),c}}},attrFn:{},attr:function(a,c,d,e){var f,g,h,i=a.nodeType;if(!a||i===3||i===8||i===2)return;if(e&&p.isFunction(p.fn[c]))return p(a)[c](d);if(typeof a.getAttribute=="undefined")return p.prop(a,c,d);h=i!==1||!p.isXMLDoc(a),h&&(c=c.toLowerCase(),g=p.attrHooks[c]||(T.test(c)?M:L));if(d!==b){if(d===null){p.removeAttr(a,c);return}return g&&"set"in g&&h&&(f=g.set(a,d,c))!==b?f:(a.setAttribute(c,""+d),d)}return g&&"get"in g&&h&&(f=g.get(a,c))!==null?f:(f=a.getAttribute(c),f===null?b:f)},removeAttr:function(a,b){var c,d,e,f,g=0;if(b&&a.nodeType===1){d=b.split(s);for(;g<d.length;g++)e=d[g],e&&(c=p.propFix[e]||e,f=T.test(e),f||p.attr(a,e,""),a.removeAttribute(U?e:c),f&&c in a&&(a[c]=!1))}},attrHooks:{type:{set:function(a,b){if(Q.test(a.nodeName)&&a.parentNode)p.error("type property can't be changed");else if(!p.support.radioValue&&b==="radio"&&p.nodeName(a,"input")){var c=a.value;return a.setAttribute("type",b),c&&(a.value=c),b}}},value:{get:function(a,b){return L&&p.nodeName(a,"button")?L.get(a,b):b in a?a.value:null},set:function(a,b,c){if(L&&p.nodeName(a,"button"))return L.set(a,b,c);a.value=b}}},propFix:{tabindex:"tabIndex",readonly:"readOnly","for":"htmlFor","class":"className",maxlength:"maxLength",cellspacing:"cellSpacing",cellpadding:"cellPadding",rowspan:"rowSpan",colspan:"colSpan",usemap:"useMap",frameborder:"frameBorder",contenteditable:"contentEditable"},prop:function(a,c,d){var e,f,g,h=a.nodeType;if(!a||h===3||h===8||h===2)return;return g=h!==1||!p.isXMLDoc(a),g&&(c=p.propFix[c]||c,f=p.propHooks[c]),d!==b?f&&"set"in f&&(e=f.set(a,d,c))!==b?e:a[c]=d:f&&"get"in f&&(e=f.get(a,c))!==null?e:a[c]},propHooks:{tabIndex:{get:function(a){var c=a.getAttributeNode("tabindex");return c&&c.specified?parseInt(c.value,10):R.test(a.nodeName)||S.test(a.nodeName)&&a.href?0:b}}}}),M={get:function(a,c){var d,e=p.prop(a,c);return e===!0||typeof e!="boolean"&&(d=a.getAttributeNode(c))&&d.nodeValue!==!1?c.toLowerCase():b},set:function(a,b,c){var d;return b===!1?p.removeAttr(a,c):(d=p.propFix[c]||c,d in a&&(a[d]=!0),a.setAttribute(c,c.toLowerCase())),c}},U||(N={name:!0,id:!0,coords:!0},L=p.valHooks.button={get:function(a,c){var d;return d=a.getAttributeNode(c),d&&(N[c]?d.value!=="":d.specified)?d.value:b},set:function(a,b,c){var d=a.getAttributeNode(c);return d||(d=e.createAttribute(c),a.setAttributeNode(d)),d.value=b+""}},p.each(["width","height"],function(a,b){p.attrHooks[b]=p.extend(p.attrHooks[b],{set:function(a,c){if(c==="")return a.setAttribute(b,"auto"),c}})}),p.attrHooks.contenteditable={get:L.get,set:function(a,b,c){b===""&&(b="false"),L.set(a,b,c)}}),p.support.hrefNormalized||p.each(["href","src","width","height"],function(a,c){p.attrHooks[c]=p.extend(p.attrHooks[c],{get:function(a){var d=a.getAttribute(c,2);return d===null?b:d}})}),p.support.style||(p.attrHooks.style={get:function(a){return a.style.cssText.toLowerCase()||b},set:function(a,b){return a.style.cssText=""+b}}),p.support.optSelected||(p.propHooks.selected=p.extend(p.propHooks.selected,{get:function(a){var b=a.parentNode;return b&&(b.selectedIndex,b.parentNode&&b.parentNode.selectedIndex),null}})),p.support.enctype||(p.propFix.enctype="encoding"),p.support.checkOn||p.each(["radio","checkbox"],function(){p.valHooks[this]={get:function(a){return a.getAttribute("value")===null?"on":a.value}}}),p.each(["radio","checkbox"],function(){p.valHooks[this]=p.extend(p.valHooks[this],{set:function(a,b){if(p.isArray(b))return a.checked=p.inArray(p(a).val(),b)>=0}})});var V=/^(?:textarea|input|select)$/i,W=/^([^\.]*|)(?:\.(.+)|)$/,X=/(?:^|\s)hover(\.\S+|)\b/,Y=/^key/,Z=/^(?:mouse|contextmenu)|click/,$=/^(?:focusinfocus|focusoutblur)$/,_=function(a){return p.event.special.hover?a:a.replace(X,"mouseenter$1 mouseleave$1")};p.event={add:function(a,c,d,e,f){var g,h,i,j,k,l,m,n,o,q,r;if(a.nodeType===3||a.nodeType===8||!c||!d||!(g=p._data(a)))return;d.handler&&(o=d,d=o.handler,f=o.selector),d.guid||(d.guid=p.guid++),i=g.events,i||(g.events=i={}),h=g.handle,h||(g.handle=h=function(a){return typeof p!="undefined"&&(!a||p.event.triggered!==a.type)?p.event.dispatch.apply(h.elem,arguments):b},h.elem=a),c=p.trim(_(c)).split(" ");for(j=0;j<c.length;j++){k=W.exec(c[j])||[],l=k[1],m=(k[2]||"").split(".").sort(),r=p.event.special[l]||{},l=(f?r.delegateType:r.bindType)||l,r=p.event.special[l]||{},n=p.extend({type:l,origType:k[1],data:e,handler:d,guid:d.guid,selector:f,namespace:m.join(".")},o),q=i[l];if(!q){q=i[l]=[],q.delegateCount=0;if(!r.setup||r.setup.call(a,e,m,h)===!1)a.addEventListener?a.addEventListener(l,h,!1):a.attachEvent&&a.attachEvent("on"+l,h)}r.add&&(r.add.call(a,n),n.handler.guid||(n.handler.guid=d.guid)),f?q.splice(q.delegateCount++,0,n):q.push(n),p.event.global[l]=!0}a=null},global:{},remove:function(a,b,c,d,e){var f,g,h,i,j,k,l,m,n,o,q,r=p.hasData(a)&&p._data(a);if(!r||!(m=r.events))return;b=p.trim(_(b||"")).split(" ");for(f=0;f<b.length;f++){g=W.exec(b[f])||[],h=i=g[1],j=g[2];if(!h){for(h in m)p.event.remove(a,h+b[f],c,d,!0);continue}n=p.event.special[h]||{},h=(d?n.delegateType:n.bindType)||h,o=m[h]||[],k=o.length,j=j?new RegExp("(^|\\.)"+j.split(".").sort().join("\\.(?:.*\\.|)")+"(\\.|$)"):null;for(l=0;l<o.length;l++)q=o[l],(e||i===q.origType)&&(!c||c.guid===q.guid)&&(!j||j.test(q.namespace))&&(!d||d===q.selector||d==="**"&&q.selector)&&(o.splice(l--,1),q.selector&&o.delegateCount--,n.remove&&n.remove.call(a,q));o.length===0&&k!==o.length&&((!n.teardown||n.teardown.call(a,j,r.handle)===!1)&&p.removeEvent(a,h,r.handle),delete m[h])}p.isEmptyObject(m)&&(delete r.handle,p.removeData(a,"events",!0))},customEvent:{getData:!0,setData:!0,changeData:!0},trigger:function(c,d,f,g){if(!f||f.nodeType!==3&&f.nodeType!==8){var h,i,j,k,l,m,n,o,q,r,s=c.type||c,t=[];if($.test(s+p.event.triggered))return;s.indexOf("!")>=0&&(s=s.slice(0,-1),i=!0),s.indexOf(".")>=0&&(t=s.split("."),s=t.shift(),t.sort());if((!f||p.event.customEvent[s])&&!p.event.global[s])return;c=typeof c=="object"?c[p.expando]?c:new p.Event(s,c):new p.Event(s),c.type=s,c.isTrigger=!0,c.exclusive=i,c.namespace=t.join("."),c.namespace_re=c.namespace?new RegExp("(^|\\.)"+t.join("\\.(?:.*\\.|)")+"(\\.|$)"):null,m=s.indexOf(":")<0?"on"+s:"";if(!f){h=p.cache;for(j in h)h[j].events&&h[j].events[s]&&p.event.trigger(c,d,h[j].handle.elem,!0);return}c.result=b,c.target||(c.target=f),d=d!=null?p.makeArray(d):[],d.unshift(c),n=p.event.special[s]||{};if(n.trigger&&n.trigger.apply(f,d)===!1)return;q=[[f,n.bindType||s]];if(!g&&!n.noBubble&&!p.isWindow(f)){r=n.delegateType||s,k=$.test(r+s)?f:f.parentNode;for(l=f;k;k=k.parentNode)q.push([k,r]),l=k;l===(f.ownerDocument||e)&&q.push([l.defaultView||l.parentWindow||a,r])}for(j=0;j<q.length&&!c.isPropagationStopped();j++)k=q[j][0],c.type=q[j][1],o=(p._data(k,"events")||{})[c.type]&&p._data(k,"handle"),o&&o.apply(k,d),o=m&&k[m],o&&p.acceptData(k)&&o.apply(k,d)===!1&&c.preventDefault();return c.type=s,!g&&!c.isDefaultPrevented()&&(!n._default||n._default.apply(f.ownerDocument,d)===!1)&&(s!=="click"||!p.nodeName(f,"a"))&&p.acceptData(f)&&m&&f[s]&&(s!=="focus"&&s!=="blur"||c.target.offsetWidth!==0)&&!p.isWindow(f)&&(l=f[m],l&&(f[m]=null),p.event.triggered=s,f[s](),p.event.triggered=b,l&&(f[m]=l)),c.result}return},dispatch:function(c){c=p.event.fix(c||a.event);var d,e,f,g,h,i,j,k,l,m,n,o=(p._data(this,"events")||{})[c.type]||[],q=o.delegateCount,r=[].slice.call(arguments),s=!c.exclusive&&!c.namespace,t=p.event.special[c.type]||{},u=[];r[0]=c,c.delegateTarget=this;if(t.preDispatch&&t.preDispatch.call(this,c)===!1)return;if(q&&(!c.button||c.type!=="click")){g=p(this),g.context=this;for(f=c.target;f!=this;f=f.parentNode||this)if(f.disabled!==!0||c.type!=="click"){i={},k=[],g[0]=f;for(d=0;d<q;d++)l=o[d],m=l.selector,i[m]===b&&(i[m]=g.is(m)),i[m]&&k.push(l);k.length&&u.push({elem:f,matches:k})}}o.length>q&&u.push({elem:this,matches:o.slice(q)});for(d=0;d<u.length&&!c.isPropagationStopped();d++){j=u[d],c.currentTarget=j.elem;for(e=0;e<j.matches.length&&!c.isImmediatePropagationStopped();e++){l=j.matches[e];if(s||!c.namespace&&!l.namespace||c.namespace_re&&c.namespace_re.test(l.namespace))c.data=l.data,c.handleObj=l,h=((p.event.special[l.origType]||{}).handle||l.handler).apply(j.elem,r),h!==b&&(c.result=h,h===!1&&(c.preventDefault(),c.stopPropagation()))}}return t.postDispatch&&t.postDispatch.call(this,c),c.result},props:"attrChange attrName relatedNode srcElement altKey bubbles cancelable ctrlKey currentTarget eventPhase metaKey relatedTarget shiftKey target timeStamp view which".split(" "),fixHooks:{},keyHooks:{props:"char charCode key keyCode".split(" "),filter:function(a,b){return a.which==null&&(a.which=b.charCode!=null?b.charCode:b.keyCode),a}},mouseHooks:{props:"button buttons clientX clientY fromElement offsetX offsetY pageX pageY screenX screenY toElement".split(" "),filter:function(a,c){var d,f,g,h=c.button,i=c.fromElement;return a.pageX==null&&c.clientX!=null&&(d=a.target.ownerDocument||e,f=d.documentElement,g=d.body,a.pageX=c.clientX+(f&&f.scrollLeft||g&&g.scrollLeft||0)-(f&&f.clientLeft||g&&g.clientLeft||0),a.pageY=c.clientY+(f&&f.scrollTop||g&&g.scrollTop||0)-(f&&f.clientTop||g&&g.clientTop||0)),!a.relatedTarget&&i&&(a.relatedTarget=i===a.target?c.toElement:i),!a.which&&h!==b&&(a.which=h&1?1:h&2?3:h&4?2:0),a}},fix:function(a){if(a[p.expando])return a;var b,c,d=a,f=p.event.fixHooks[a.type]||{},g=f.props?this.props.concat(f.props):this.props;a=p.Event(d);for(b=g.length;b;)c=g[--b],a[c]=d[c];return a.target||(a.target=d.srcElement||e),a.target.nodeType===3&&(a.target=a.target.parentNode),a.metaKey=!!a.metaKey,f.filter?f.filter(a,d):a},special:{ready:{setup:p.bindReady},load:{noBubble:!0},focus:{delegateType:"focusin"},blur:{delegateType:"focusout"},beforeunload:{setup:function(a,b,c){p.isWindow(this)&&(this.onbeforeunload=c)},teardown:function(a,b){this.onbeforeunload===b&&(this.onbeforeunload=null)}}},simulate:function(a,b,c,d){var e=p.extend(new p.Event,c,{type:a,isSimulated:!0,originalEvent:{}});d?p.event.trigger(e,null,b):p.event.dispatch.call(b,e),e.isDefaultPrevented()&&c.preventDefault()}},p.event.handle=p.event.dispatch,p.removeEvent=e.removeEventListener?function(a,b,c){a.removeEventListener&&a.removeEventListener(b,c,!1)}:function(a,b,c){var d="on"+b;a.detachEvent&&(typeof a[d]=="undefined"&&(a[d]=null),a.detachEvent(d,c))},p.Event=function(a,b){if(this instanceof p.Event)a&&a.type?(this.originalEvent=a,this.type=a.type,this.isDefaultPrevented=a.defaultPrevented||a.returnValue===!1||a.getPreventDefault&&a.getPreventDefault()?bb:ba):this.type=a,b&&p.extend(this,b),this.timeStamp=a&&a.timeStamp||p.now(),this[p.expando]=!0;else return new p.Event(a,b)},p.Event.prototype={preventDefault:function(){this.isDefaultPrevented=bb;var a=this.originalEvent;if(!a)return;a.preventDefault?a.preventDefault():a.returnValue=!1},stopPropagation:function(){this.isPropagationStopped=bb;var a=this.originalEvent;if(!a)return;a.stopPropagation&&a.stopPropagation(),a.cancelBubble=!0},stopImmediatePropagation:function(){this.isImmediatePropagationStopped=bb,this.stopPropagation()},isDefaultPrevented:ba,isPropagationStopped:ba,isImmediatePropagationStopped:ba},p.each({mouseenter:"mouseover",mouseleave:"mouseout"},function(a,b){p.event.special[a]={delegateType:b,bindType:b,handle:function(a){var c,d=this,e=a.relatedTarget,f=a.handleObj,g=f.selector;if(!e||e!==d&&!p.contains(d,e))a.type=f.origType,c=f.handler.apply(this,arguments),a.type=b;return c}}}),p.support.submitBubbles||(p.event.special.submit={setup:function(){if(p.nodeName(this,"form"))return!1;p.event.add(this,"click._submit keypress._submit",function(a){var c=a.target,d=p.nodeName(c,"input")||p.nodeName(c,"button")?c.form:b;d&&!p._data(d,"_submit_attached")&&(p.event.add(d,"submit._submit",function(a){a._submit_bubble=!0}),p._data(d,"_submit_attached",!0))})},postDispatch:function(a){a._submit_bubble&&(delete a._submit_bubble,this.parentNode&&!a.isTrigger&&p.event.simulate("submit",this.parentNode,a,!0))},teardown:function(){if(p.nodeName(this,"form"))return!1;p.event.remove(this,"._submit")}}),p.support.changeBubbles||(p.event.special.change={setup:function(){if(V.test(this.nodeName)){if(this.type==="checkbox"||this.type==="radio")p.event.add(this,"propertychange._change",function(a){a.originalEvent.propertyName==="checked"&&(this._just_changed=!0)}),p.event.add(this,"click._change",function(a){this._just_changed&&!a.isTrigger&&(this._just_changed=!1),p.event.simulate("change",this,a,!0)});return!1}p.event.add(this,"beforeactivate._change",function(a){var b=a.target;V.test(b.nodeName)&&!p._data(b,"_change_attached")&&(p.event.add(b,"change._change",function(a){this.parentNode&&!a.isSimulated&&!a.isTrigger&&p.event.simulate("change",this.parentNode,a,!0)}),p._data(b,"_change_attached",!0))})},handle:function(a){var b=a.target;if(this!==b||a.isSimulated||a.isTrigger||b.type!=="radio"&&b.type!=="checkbox")return a.handleObj.handler.apply(this,arguments)},teardown:function(){return p.event.remove(this,"._change"),V.test(this.nodeName)}}),p.support.focusinBubbles||p.each({focus:"focusin",blur:"focusout"},function(a,b){var c=0,d=function(a){p.event.simulate(b,a.target,p.event.fix(a),!0)};p.event.special[b]={setup:function(){c++===0&&e.addEventListener(a,d,!0)},teardown:function(){--c===0&&e.removeEventListener(a,d,!0)}}}),p.fn.extend({on:function(a,c,d,e,f){var g,h;if(typeof a=="object"){typeof c!="string"&&(d=d||c,c=b);for(h in a)this.on(h,c,d,a[h],f);return this}d==null&&e==null?(e=c,d=c=b):e==null&&(typeof c=="string"?(e=d,d=b):(e=d,d=c,c=b));if(e===!1)e=ba;else if(!e)return this;return f===1&&(g=e,e=function(a){return p().off(a),g.apply(this,arguments)},e.guid=g.guid||(g.guid=p.guid++)),this.each(function(){p.event.add(this,a,e,d,c)})},one:function(a,b,c,d){return this.on(a,b,c,d,1)},off:function(a,c,d){var e,f;if(a&&a.preventDefault&&a.handleObj)return e=a.handleObj,p(a.delegateTarget).off(e.namespace?e.origType+"."+e.namespace:e.origType,e.selector,e.handler),this;if(typeof a=="object"){for(f in a)this.off(f,c,a[f]);return this}if(c===!1||typeof c=="function")d=c,c=b;return d===!1&&(d=ba),this.each(function(){p.event.remove(this,a,d,c)})},bind:function(a,b,c){return this.on(a,null,b,c)},unbind:function(a,b){return this.off(a,null,b)},live:function(a,b,c){return p(this.context).on(a,this.selector,b,c),this},die:function(a,b){return p(this.context).off(a,this.selector||"**",b),this},delegate:function(a,b,c,d){return this.on(b,a,c,d)},undelegate:function(a,b,c){return arguments.length==1?this.off(a,"**"):this.off(b,a||"**",c)},trigger:function(a,b){return this.each(function(){p.event.trigger(a,b,this)})},triggerHandler:function(a,b){if(this[0])return p.event.trigger(a,b,this[0],!0)},toggle:function(a){var b=arguments,c=a.guid||p.guid++,d=0,e=function(c){var e=(p._data(this,"lastToggle"+a.guid)||0)%d;return p._data(this,"lastToggle"+a.guid,e+1),c.preventDefault(),b[e].apply(this,arguments)||!1};e.guid=c;while(d<b.length)b[d++].guid=c;return this.click(e)},hover:function(a,b){return this.mouseenter(a).mouseleave(b||a)}}),p.each("blur focus focusin focusout load resize scroll unload click dblclick mousedown mouseup mousemove mouseover mouseout mouseenter mouseleave change select submit keydown keypress keyup error contextmenu".split(" "),function(a,b){p.fn[b]=function(a,c){return c==null&&(c=a,a=null),arguments.length>0?this.on(b,null,a,c):this.trigger(b)},Y.test(b)&&(p.event.fixHooks[b]=p.event.keyHooks),Z.test(b)&&(p.event.fixHooks[b]=p.event.mouseHooks)}),function(a,b){function bd(a,b,c,d){var e=0,f=b.length;for(;e<f;e++)Z(a,b[e],c,d)}function be(a,b,c,d,e,f){var g,h=$.setFilters[b.toLowerCase()];return h||Z.error(b),(a||!(g=e))&&bd(a||"*",d,g=[],e),g.length>0?h(g,c,f):[]}function bf(a,c,d,e,f){var g,h,i,j,k,l,m,n,p=0,q=f.length,s=L.POS,t=new RegExp("^"+s.source+"(?!"+r+")","i"),u=function(){var a=1,c=arguments.length-2;for(;a<c;a++)arguments[a]===b&&(g[a]=b)};for(;p<q;p++){s.exec(""),a=f[p],j=[],i=0,k=e;while(g=s.exec(a)){n=s.lastIndex=g.index+g[0].length;if(n>i){m=a.slice(i,g.index),i=n,l=[c],B.test(m)&&(k&&(l=k),k=e);if(h=H.test(m))m=m.slice(0,-5).replace(B,"$&*");g.length>1&&g[0].replace(t,u),k=be(m,g[1],g[2],l,k,h)}}k?(j=j.concat(k),(m=a.slice(i))&&m!==")"?B.test(m)?bd(m,j,d,e):Z(m,c,d,e?e.concat(k):k):o.apply(d,j)):Z(a,c,d,e)}return q===1?d:Z.uniqueSort(d)}function bg(a,b,c){var d,e,f,g=[],i=0,j=D.exec(a),k=!j.pop()&&!j.pop(),l=k&&a.match(C)||[""],m=$.preFilter,n=$.filter,o=!c&&b!==h;for(;(e=l[i])!=null&&k;i++){g.push(d=[]),o&&(e=" "+e);while(e){k=!1;if(j=B.exec(e))e=e.slice(j[0].length),k=d.push({part:j.pop().replace(A," "),captures:j});for(f in n)(j=L[f].exec(e))&&(!m[f]||(j=m[f](j,b,c)))&&(e=e.slice(j.shift().length),k=d.push({part:f,captures:j}));if(!k)break}}return k||Z.error(a),g}function bh(a,b,e){var f=b.dir,g=m++;return a||(a=function(a){return a===e}),b.first?function(b,c){while(b=b[f])if(b.nodeType===1)return a(b,c)&&b}:function(b,e){var h,i=g+"."+d,j=i+"."+c;while(b=b[f])if(b.nodeType===1){if((h=b[q])===j)return b.sizset;if(typeof h=="string"&&h.indexOf(i)===0){if(b.sizset)return b}else{b[q]=j;if(a(b,e))return b.sizset=!0,b;b.sizset=!1}}}}function bi(a,b){return a?function(c,d){var e=b(c,d);return e&&a(e===!0?c:e,d)}:b}function bj(a,b,c){var d,e,f=0;for(;d=a[f];f++)$.relative[d.part]?e=bh(e,$.relative[d.part],b):(d.captures.push(b,c),e=bi(e,$.filter[d.part].apply(null,d.captures)));return e}function bk(a){return function(b,c){var d,e=0;for(;d=a[e];e++)if(d(b,c))return!0;return!1}}var c,d,e,f,g,h=a.document,i=h.documentElement,j="undefined",k=!1,l=!0,m=0,n=[].slice,o=[].push,q=("sizcache"+Math.random()).replace(".",""),r="[\\x20\\t\\r\\n\\f]",s="(?:\\\\.|[-\\w]|[^\\x00-\\xa0])+",t=s.replace("w","w#"),u="([*^$|!~]?=)",v="\\["+r+"*("+s+")"+r+"*(?:"+u+r+"*(?:(['\"])((?:\\\\.|[^\\\\])*?)\\3|("+t+")|)|)"+r+"*\\]",w=":("+s+")(?:\\((?:(['\"])((?:\\\\.|[^\\\\])*?)\\2|((?:[^,]|\\\\,|(?:,(?=[^\\[]*\\]))|(?:,(?=[^\\(]*\\))))*))\\)|)",x=":(nth|eq|gt|lt|first|last|even|odd)(?:\\((\\d*)\\)|)(?=[^-]|$)",y=r+"*([\\x20\\t\\r\\n\\f>+~])"+r+"*",z="(?=[^\\x20\\t\\r\\n\\f])(?:\\\\.|"+v+"|"+w.replace(2,7)+"|[^\\\\(),])+",A=new RegExp("^"+r+"+|((?:^|[^\\\\])(?:\\\\.)*)"+r+"+$","g"),B=new RegExp("^"+y),C=new RegExp(z+"?(?="+r+"*,|$)","g"),D=new RegExp("^(?:(?!,)(?:(?:^|,)"+r+"*"+z+")*?|"+r+"*(.*?))(\\)|$)"),E=new RegExp(z.slice(19,-6)+"\\x20\\t\\r\\n\\f>+~])+|"+y,"g"),F=/^(?:#([\w\-]+)|(\w+)|\.([\w\-]+))$/,G=/[\x20\t\r\n\f]*[+~]/,H=/:not\($/,I=/h\d/i,J=/input|select|textarea|button/i,K=/\\(?!\\)/g,L={ID:new RegExp("^#("+s+")"),CLASS:new RegExp("^\\.("+s+")"),NAME:new RegExp("^\\[name=['\"]?("+s+")['\"]?\\]"),TAG:new RegExp("^("+s.replace("[-","[-\\*")+")"),ATTR:new RegExp("^"+v),PSEUDO:new RegExp("^"+w),CHILD:new RegExp("^:(only|nth|last|first)-child(?:\\("+r+"*(even|odd|(([+-]|)(\\d*)n|)"+r+"*(?:([+-]|)"+r+"*(\\d+)|))"+r+"*\\)|)","i"),POS:new RegExp(x,"ig"),needsContext:new RegExp("^"+r+"*[>+~]|"+x,"i")},M={},N=[],O={},P=[],Q=function(a){return a.sizzleFilter=!0,a},R=function(a){return function(b){return b.nodeName.toLowerCase()==="input"&&b.type===a}},S=function(a){return function(b){var c=b.nodeName.toLowerCase();return(c==="input"||c==="button")&&b.type===a}},T=function(a){var b=!1,c=h.createElement("div");try{b=a(c)}catch(d){}return c=null,b},U=T(function(a){a.innerHTML="<select></select>";var b=typeof a.lastChild.getAttribute("multiple");return b!=="boolean"&&b!=="string"}),V=T(function(a){a.id=q+0,a.innerHTML="<a name='"+q+"'></a><div name='"+q+"'></div>",i.insertBefore(a,i.firstChild);var b=h.getElementsByName&&h.getElementsByName(q).length===2+h.getElementsByName(q+0).length;return g=!h.getElementById(q),i.removeChild(a),b}),W=T(function(a){return a.appendChild(h.createComment("")),a.getElementsByTagName("*").length===0}),X=T(function(a){return a.innerHTML="<a href='#'></a>",a.firstChild&&typeof a.firstChild.getAttribute!==j&&a.firstChild.getAttribute("href")==="#"}),Y=T(function(a){return a.innerHTML="<div class='hidden e'></div><div class='hidden'></div>",!a.getElementsByClassName||a.getElementsByClassName("e").length===0?!1:(a.lastChild.className="e",a.getElementsByClassName("e").length!==1)}),Z=function(a,b,c,d){c=c||[],b=b||h;var e,f,g,i,j=b.nodeType;if(j!==1&&j!==9)return[];if(!a||typeof a!="string")]]></xsl:text>
					<xsl:text disable-output-escaping="yes"><![CDATA[ return c;g=ba(b);if(!g&&!d)if(e=F.exec(a))if(i=e[1]){if(j===9){f=b.getElementById(i);if(!f||!f.parentNode)return c;if(f.id===i)return c.push(f),c}else if(b.ownerDocument&&(f=b.ownerDocument.getElementById(i))&&bb(b,f)&&f.id===i)return c.push(f),c}else{if(e[2])return o.apply(c,n.call(b.getElementsByTagName(a),0)),c;if((i=e[3])&&Y&&b.getElementsByClassName)return o.apply(c,n.call(b.getElementsByClassName(i),0)),c}return bm(a,b,c,d,g)},$=Z.selectors={cacheLength:50,match:L,order:["ID","TAG"],attrHandle:{},createPseudo:Q,find:{ID:g?function(a,b,c){if(typeof b.getElementById!==j&&!c){var d=b.getElementById(a);return d&&d.parentNode?[d]:[]}}:function(a,c,d){if(typeof c.getElementById!==j&&!d){var e=c.getElementById(a);return e?e.id===a||typeof e.getAttributeNode!==j&&e.getAttributeNode("id").value===a?[e]:b:[]}},TAG:W?function(a,b){if(typeof b.getElementsByTagName!==j)return b.getElementsByTagName(a)}:function(a,b){var c=b.getElementsByTagName(a);if(a==="*"){var d,e=[],f=0;for(;d=c[f];f++)d.nodeType===1&&e.push(d);return e}return c}},relative:{">":{dir:"parentNode",first:!0}," ":{dir:"parentNode"},"+":{dir:"previousSibling",first:!0},"~":{dir:"previousSibling"}},preFilter:{ATTR:function(a){return a[1]=a[1].replace(K,""),a[3]=(a[4]||a[5]||"").replace(K,""),a[2]==="~="&&(a[3]=" "+a[3]+" "),a.slice(0,4)},CHILD:function(a){return a[1]=a[1].toLowerCase(),a[1]==="nth"?(a[2]||Z.error(a[0]),a[3]=+(a[3]?a[4]+(a[5]||1):2*(a[2]==="even"||a[2]==="odd")),a[4]=+(a[6]+a[7]||a[2]==="odd")):a[2]&&Z.error(a[0]),a},PSEUDO:function(a){var b,c=a[4];return L.CHILD.test(a[0])?null:(c&&(b=D.exec(c))&&b.pop()&&(a[0]=a[0].slice(0,b[0].length-c.length-1),c=b[0].slice(0,-1)),a.splice(2,3,c||a[3]),a)}},filter:{ID:g?function(a){return a=a.replace(K,""),function(b){return b.getAttribute("id")===a}}:function(a){return a=a.replace(K,""),function(b){var c=typeof b.getAttributeNode!==j&&b.getAttributeNode("id");return c&&c.value===a}},TAG:function(a){return a==="*"?function(){return!0}:(a=a.replace(K,"").toLowerCase(),function(b){return b.nodeName&&b.nodeName.toLowerCase()===a})},CLASS:function(a){var b=M[a];return b||(b=M[a]=new RegExp("(^|"+r+")"+a+"("+r+"|$)"),N.push(a),N.length>$.cacheLength&&delete M[N.shift()]),function(a){return b.test(a.className||typeof a.getAttribute!==j&&a.getAttribute("class")||"")}},ATTR:function(a,b,c){return b?function(d){var e=Z.attr(d,a),f=e+"";if(e==null)return b==="!=";switch(b){case"=":return f===c;case"!=":return f!==c;case"^=":return c&&f.indexOf(c)===0;case"*=":return c&&f.indexOf(c)>-1;case"$=":return c&&f.substr(f.length-c.length)===c;case"~=":return(" "+f+" ").indexOf(c)>-1;case"|=":return f===c||f.substr(0,c.length+1)===c+"-"}}:function(b){return Z.attr(b,a)!=null}},CHILD:function(a,b,c,d){if(a==="nth"){var e=m++;return function(a){var b,f,g=0,h=a;if(c===1&&d===0)return!0;b=a.parentNode;if(b&&(b[q]!==e||!a.sizset)){for(h=b.firstChild;h;h=h.nextSibling)if(h.nodeType===1){h.sizset=++g;if(h===a)break}b[q]=e}return f=a.sizset-d,c===0?f===0:f%c===0&&f/c>=0}}return function(b){var c=b;switch(a){case"only":case"first":while(c=c.previousSibling)if(c.nodeType===1)return!1;if(a==="first")return!0;c=b;case"last":while(c=c.nextSibling)if(c.nodeType===1)return!1;return!0}}},PSEUDO:function(a,b,c,d){var e=$.pseudos[a]||$.pseudos[a.toLowerCase()];return e||Z.error("unsupported pseudo: "+a),e.sizzleFilter?e(b,c,d):e}},pseudos:{not:Q(function(a,b,c){var d=bl(a.replace(A,"$1"),b,c);return function(a){return!d(a)}}),enabled:function(a){return a.disabled===!1},disabled:function(a){return a.disabled===!0},checked:function(a){var b=a.nodeName.toLowerCase();return b==="input"&&!!a.checked||b==="option"&&!!a.selected},selected:function(a){return a.parentNode&&a.parentNode.selectedIndex,a.selected===!0},parent:function(a){return!$.pseudos.empty(a)},empty:function(a){var b;a=a.firstChild;while(a){if(a.nodeName>"@"||(b=a.nodeType)===3||b===4)return!1;a=a.nextSibling}return!0},contains:Q(function(a){return function(b){return(b.textContent||b.innerText||bc(b)).indexOf(a)>-1}}),has:Q(function(a){return function(b){return Z(a,b).length>0}}),header:function(a){return I.test(a.nodeName)},text:function(a){var b,c;return a.nodeName.toLowerCase()==="input"&&(b=a.type)==="text"&&((c=a.getAttribute("type"))==null||c.toLowerCase()===b)},radio:R("radio"),checkbox:R("checkbox"),file:R("file"),password:R("password"),image:R("image"),submit:S("submit"),reset:S("reset"),button:function(a){var b=a.nodeName.toLowerCase();return b==="input"&&a.type==="button"||b==="button"},input:function(a){return J.test(a.nodeName)},focus:function(a){var b=a.ownerDocument;return a===b.activeElement&&(!b.hasFocus||b.hasFocus())&&(!!a.type||!!a.href)},active:function(a){return a===a.ownerDocument.activeElement}},setFilters:{first:function(a,b,c){return c?a.slice(1):[a[0]]},last:function(a,b,c){var d=a.pop();return c?a:[d]},even:function(a,b,c){var d=[],e=c?1:0,f=a.length;for(;e<f;e=e+2)d.push(a[e]);return d},odd:function(a,b,c){var d=[],e=c?0:1,f=a.length;for(;e<f;e=e+2)d.push(a[e]);return d},lt:function(a,b,c){return c?a.slice(+b):a.slice(0,+b)},gt:function(a,b,c){return c?a.slice(0,+b+1):a.slice(+b+1)},eq:function(a,b,c){var d=a.splice(+b,1);return c?a:d}}};$.setFilters.nth=$.setFilters.eq,$.filters=$.pseudos,X||($.attrHandle={href:function(a){return a.getAttribute("href",2)},type:function(a){return a.getAttribute("type")}}),V&&($.order.push("NAME"),$.find.NAME=function(a,b){if(typeof b.getElementsByName!==j)return b.getElementsByName(a)}),Y&&($.order.splice(1,0,"CLASS"),$.find.CLASS=function(a,b,c){if(typeof b.getElementsByClassName!==j&&!c)return b.getElementsByClassName(a)});try{n.call(i.childNodes,0)[0].nodeType}catch(_){n=function(a){var b,c=[];for(;b=this[a];a++)c.push(b);return c}}var ba=Z.isXML=function(a){var b=a&&(a.ownerDocument||a).documentElement;return b?b.nodeName!=="HTML":!1},bb=Z.contains=i.compareDocumentPosition?function(a,b){return!!(a.compareDocumentPosition(b)&16)}:i.contains?function(a,b){var c=a.nodeType===9?a.documentElement:a,d=b.parentNode;return a===d||!!(d&&d.nodeType===1&&c.contains&&c.contains(d))}:function(a,b){while(b=b.parentNode)if(b===a)return!0;return!1},bc=Z.getText=function(a){var b,c="",d=0,e=a.nodeType;if(e){if(e===1||e===9||e===11){if(typeof a.textContent=="string")return a.textContent;for(a=a.firstChild;a;a=a.nextSibling)c+=bc(a)}else if(e===3||e===4)return a.nodeValue}else for(;b=a[d];d++)c+=bc(b);return c};Z.attr=function(a,b){var c,d=ba(a);return d||(b=b.toLowerCase()),$.attrHandle[b]?$.attrHandle[b](a):U||d?a.getAttribute(b):(c=a.getAttributeNode(b),c?typeof a[b]=="boolean"?a[b]?b:null:c.specified?c.value:null:null)},Z.error=function(a){throw new Error("Syntax error, unrecognized expression: "+a)},[0,0].sort(function(){return l=0}),i.compareDocumentPosition?e=function(a,b){return a===b?(k=!0,0):(!a.compareDocumentPosition||!b.compareDocumentPosition?a.compareDocumentPosition:a.compareDocumentPosition(b)&4)?-1:1}:(e=function(a,b){if(a===b)return k=!0,0;if(a.sourceIndex&&b.sourceIndex)return a.sourceIndex-b.sourceIndex;var c,d,e=[],g=[],h=a.parentNode,i=b.parentNode,j=h;if(h===i)return f(a,b);if(!h)return-1;if(!i)return 1;while(j)e.unshift(j),j=j.parentNode;j=i;while(j)g.unshift(j),j=j.parentNode;c=e.length,d=g.length;for(var l=0;l<c&&l<d;l++)if(e[l]!==g[l])return f(e[l],g[l]);return l===c?f(a,g[l],-1):f(e[l],b,1)},f=function(a,b,c){if(a===b)return c;var d=a.nextSibling;while(d){if(d===b)return-1;d=d.nextSibling}return 1}),Z.uniqueSort=function(a){var b,c=1;if(e){k=l,a.sort(e);if(k)for(;b=a[c];c++)b===a[c-1]&&a.splice(c--,1)}return a};var bl=Z.compile=function(a,b,c){var d,e,f,g=O[a];if(g&&g.context===b)return g;e=bg(a,b,c);for(f=0;d=e[f];f++)e[f]=bj(d,b,c);return g=O[a]=bk(e),g.context=b,g.runs=g.dirruns=0,P.push(a),P.length>$.cacheLength&&delete O[P.shift()],g};Z.matches=function(a,b){return Z(a,null,null,b)},Z.matchesSelector=function(a,b){return Z(b,null,null,[a]).length>0};var bm=function(a,b,e,f,g){a=a.replace(A,"$1");var h,i,j,k,l,m,p,q,r,s=a.match(C),t=a.match(E),u=b.nodeType;if(L.POS.test(a))return bf(a,b,e,f,s);if(f)h=n.call(f,0);else if(s&&s.length===1){if(t.length>1&&u===9&&!g&&(s=L.ID.exec(t[0]))){b=$.find.ID(s[1],b,g)[0];if(!b)return e;a=a.slice(t.shift().length)}q=(s=G.exec(t[0]))&&!s.index&&b.parentNode||b,r=t.pop(),m=r.split(":not")[0];for(j=0,k=$.order.length;j<k;j++){p=$.order[j];if(s=L[p].exec(m)){h=$.find[p]((s[1]||"").replace(K,""),q,g);if(h==null)continue;m===r&&(a=a.slice(0,a.length-r.length)+m.replace(L[p],""),a||o.apply(e,n.call(h,0)));break}}}if(a){i=bl(a,b,g),d=i.dirruns++,h==null&&(h=$.find.TAG("*",G.test(a)&&b.parentNode||b));for(j=0;l=h[j];j++)c=i.runs++,i(l,b)&&e.push(l)}return e};h.querySelectorAll&&function(){var a,b=bm,c=/'|\\/g,d=/\=[\x20\t\r\n\f]*([^'"\]]*)[\x20\t\r\n\f]*\]/g,e=[],f=[":active"],g=i.matchesSelector||i.mozMatchesSelector||i.webkitMatchesSelector||i.oMatchesSelector||i.msMatchesSelector;T(function(a){a.innerHTML="<select><option selected></option></select>",a.querySelectorAll("[selected]").length||e.push("\\["+r+"*(?:checked|disabled|ismap|multiple|readonly|selected|value)"),a.querySelectorAll(":checked").length||e.push(":checked")}),T(function(a){a.innerHTML="<p test=''></p>",a.querySelectorAll("[test^='']").length&&e.push("[*^$]="+r+"*(?:\"\"|'')"),a.innerHTML="<input type='hidden'>",a.querySelectorAll(":enabled").length||e.push(":enabled",":disabled")}),e=e.length&&new RegExp(e.join("|")),bm=function(a,d,f,g,h){if(!g&&!h&&(!e||!e.test(a)))if(d.nodeType===9)try{return o.apply(f,n.call(d.querySelectorAll(a),0)),f}catch(i){}else if(d.nodeType===1&&d.nodeName.toLowerCase()!=="object"){var j=d.getAttribute("id"),k=j||q,l=G.test(a)&&d.parentNode||d;j?k=k.replace(c,"\\$&"):d.setAttribute("id",k);try{return o.apply(f,n.call(l.querySelectorAll(a.replace(C,"[id='"+k+"'] $&")),0)),f}catch(i){}finally{j||d.removeAttribute("id")}}return b(a,d,f,g,h)},g&&(T(function(b){a=g.call(b,"div");try{g.call(b,"[test!='']:sizzle"),f.push($.match.PSEUDO)}catch(c){}}),f=new RegExp(f.join("|")),Z.matchesSelector=function(b,c){c=c.replace(d,"='$1']");if(!ba(b)&&!f.test(c)&&(!e||!e.test(c)))try{var h=g.call(b,c);if(h||a||b.document&&b.document.nodeType!==11)return h}catch(i){}return Z(c,null,null,[b]).length>0})}(),Z.attr=p.attr,p.find=Z,p.expr=Z.selectors,p.expr[":"]=p.expr.pseudos,p.unique=Z.uniqueSort,p.text=Z.getText,p.isXMLDoc=Z.isXML,p.contains=Z.contains}(a);var bc=/Until$/,bd=/^(?:parents|prev(?:Until|All))/,be=/^.[^:#\[\.,]*$/,bf=p.expr.match.needsContext,bg={children:!0,contents:!0,next:!0,prev:!0};p.fn.extend({find:function(a){var b,c,d,e,f,g,h=this;if(typeof a!="string")return p(a).filter(function(){for(b=0,c=h.length;b<c;b++)if(p.contains(h[b],this))return!0});g=this.pushStack("","find",a);for(b=0,c=this.length;b<c;b++){d=g.length,p.find(a,this[b],g);if(b>0)for(e=d;e<g.length;e++)for(f=0;f<d;f++)if(g[f]===g[e]){g.splice(e--,1);break}}return g},has:function(a){var b,c=p(a,this),d=c.length;return this.filter(function(){for(b=0;b<d;b++)if(p.contains(this,c[b]))return!0})},not:function(a){return this.pushStack(bj(this,a,!1),"not",a)},filter:function(a){return this.pushStack(bj(this,a,!0),"filter",a)},is:function(a){return!!a&&(typeof a=="string"?bf.test(a)?p(a,this.context).index(this[0])>=0:p.filter(a,this).length>0:this.filter(a).length>0)},closest:function(a,b){var c,d=0,e=this.length,f=[],g=bf.test(a)||typeof a!="string"?p(a,b||this.context):0;for(;d<e;d++){c=this[d];while(c&&c.ownerDocument&&c!==b&&c.nodeType!==11){if(g?g.index(c)>-1:p.find.matchesSelector(c,a)){f.push(c);break}c=c.parentNode}}return f=f.length>1?p.unique(f):f,this.pushStack(f,"closest",a)},index:function(a){return a?typeof a=="string"?p.inArray(this[0],p(a)):p.inArray(a.jquery?a[0]:a,this):this[0]&&this[0].parentNode?this.prevAll().length:-1},add:function(a,b){var c=typeof a=="string"?p(a,b):p.makeArray(a&&a.nodeType?[a]:a),d=p.merge(this.get(),c);return this.pushStack(bh(c[0])||bh(d[0])?d:p.unique(d))},addBack:function(a){return this.add(a==null?this.prevObject:this.prevObject.filter(a))}}),p.fn.andSelf=p.fn.addBack,p.each({parent:function(a){var b=a.parentNode;return b&&b.nodeType!==11?b:null},parents:function(a){return p.dir(a,"parentNode")},parentsUntil:function(a,b,c){return p.dir(a,"parentNode",c)},next:function(a){return bi(a,"nextSibling")},prev:function(a){return bi(a,"previousSibling")},nextAll:function(a){return p.dir(a,"nextSibling")},prevAll:function(a){return p.dir(a,"previousSibling")},nextUntil:function(a,b,c){return p.dir(a,"nextSibling",c)},prevUntil:function(a,b,c){return p.dir(a,"previousSibling",c)},siblings:function(a){return p.sibling((a.parentNode||{}).firstChild,a)},children:function(a){return p.sibling(a.firstChild)},contents:function(a){return p.nodeName(a,"iframe")?a.contentDocument||a.contentWindow.document:p.merge([],a.childNodes)}},function(a,b){p.fn[a]=function(c,d){var e=p.map(this,b,c);return bc.test(a)||(d=c),d&&typeof d=="string"&&(e=p.filter(d,e)),e=this.length>1&&!bg[a]?p.unique(e):e,this.length>1&&bd.test(a)&&(e=e.reverse()),this.pushStack(e,a,k.call(arguments).join(","))}}),p.extend({filter:function(a,b,c){return c&&(a=":not("+a+")"),b.length===1?p.find.matchesSelector(b[0],a)?[b[0]]:[]:p.find.matches(a,b)},dir:function(a,c,d){var e=[],f=a[c];while(f&&f.nodeType!==9&&(d===b||f.nodeType!==1||!p(f).is(d)))f.nodeType===1&&e.push(f),f=f[c];return e},sibling:function(a,b){var c=[];for(;a;a=a.nextSibling)a.nodeType===1&&a!==b&&c.push(a);return c}});var bl="abbr|article|aside|audio|bdi|canvas|data|datalist|details|figcaption|figure|footer|header|hgroup|mark|meter|nav|output|progress|section|summary|time|video",bm=/ jQuery\d+="(?:null|\d+)"/g,bn=/^\s+/,bo=/<(?!area|br|col|embed|hr|img|input|link|meta|param)(([\w:]+)[^>]*)\/>/gi,bp=/<([\w:]+)/,bq=/<tbody/i,br=/<|&#?\w+;/,bs=/<(?:script|style|link)/i,bt=/<(?:script|object|embed|option|style)/i,bu=new RegExp("<(?:"+bl+")[\\s/>]","i"),bv=/^(?:checkbox|radio)$/,bw=/checked\s*(?:[^=]|=\s*.checked.)/i,bx=/\/(java|ecma)script/i,by=/^\s*<!(?:\[CDATA\[|\-\-)|[\]\-]{2}>\s*$/g,bz={option:[1,"<select multiple='multiple'>","</select>"],legend:[1,"<fieldset>","</fieldset>"],thead:[1,"<table>","</table>"],tr:[2,"<table><tbody>","</tbody></table>"],td:[3,"<table><tbody><tr>","</tr></tbody></table>"],col:[2,"<table><tbody></tbody><colgroup>","</colgroup></table>"],area:[1,"<map>","</map>"],_default:[0,"",""]},bA=bk(e),bB=bA.appendChild(e.createElement("div"));bz.optgroup=bz.option,bz.tbody=bz.tfoot=bz.colgroup=bz.caption=bz.thead,bz.th=bz.td,p.support.htmlSerialize||(bz._default=[1,"X<div>","</div>"]),p.fn.extend({text:function(a){return p.access(this,function(a){return a===b?p.text(this):this.empty().append((this[0]&&this[0].ownerDocument||e).createTextNode(a))},null,a,arguments.length)},wrapAll:function(a){if(p.isFunction(a))return this.each(function(b){p(this).wrapAll(a.call(this,b))});if(this[0]){var b=p(a,this[0].ownerDocument).eq(0).clone(!0);this[0].parentNode&&b.insertBefore(this[0]),b.map(function(){var a=this;while(a.firstChild&&a.firstChild.nodeType===1)a=a.firstChild;return a}).append(this)}return this},wrapInner:function(a){return p.isFunction(a)?this.each(function(b){p(this).wrapInner(a.call(this,b))}):this.each(function(){var b=p(this),c=b.contents();c.length?c.wrapAll(a):b.append(a)})},wrap:function(a){var b=p.isFunction(a);return this.each(function(c){p(this).wrapAll(b?a.call(this,c):a)})},unwrap:function(){return this.parent().each(function(){p.nodeName(this,"body")||p(this).replaceWith(this.childNodes)}).end()},append:function(){return this.domManip(arguments,!0,function(a){(this.nodeType===1||this.nodeType===11)&&this.appendChild(a)})},prepend:function(){return this.domManip(arguments,!0,function(a){(this.nodeType===1||this.nodeType===11)&&this.insertBefore(a,this.firstChild)})},before:function(){if(!bh(this[0]))return this.domManip(arguments,!1,function(a){this.parentNode.insertBefore(a,this)});if(arguments.length){var a=p.clean(arguments);return this.pushStack(p.merge(a,this),"before",this.selector)}},after:function(){if(!bh(this[0]))return this.domManip(arguments,!1,function(a){this.parentNode.insertBefore(a,this.nextSibling)});if(arguments.length){var a=p.clean(arguments);return this.pushStack(p.merge(this,a),"after",this.selector)}},remove:function(a,b){var c,d=0;for(;(c=this[d])!=null;d++)if(!a||p.filter(a,[c]).length)!b&&c.nodeType===1&&(p.cleanData(c.getElementsByTagName("*")),p.cleanData([c])),c.parentNode&&c.parentNode.removeChild(c);return this},empty:function(){var a,b=0;for(;(a=this[b])!=null;b++){a.nodeType===1&&p.cleanData(a.getElementsByTagName("*"));while(a.firstChild)a.removeChild(a.firstChild)}return this},clone:function(a,b){return a=a==null?!1:a,b=b==null?a:b,this.map(function(){return p.clone(this,a,b)})},html:function(a){return p.access(this,function(a){var c=this[0]||{},d=0,e=this.length;if(a===b)return c.nodeType===1?c.innerHTML.replace(bm,""):b;if(typeof a=="string"&&!bs.test(a)&&(p.support.htmlSerialize||!bu.test(a))&&(p.support.leadingWhitespace||!bn.test(a))&&!bz[(bp.exec(a)||["",""])[1].toLowerCase()]){a=a.replace(bo,"<$1></$2>");try{for(;d<e;d++)c=this[d]||{},c.nodeType===1&&(p.cleanData(c.getElementsByTagName("*")),c.innerHTML=a);c=0}catch(f){}}c&&this.empty().append(a)},null,a,arguments.length)},replaceWith:function(a){return bh(this[0])?this.length?this.pushStack(p(p.isFunction(a)?a():a),"replaceWith",a):this:p.isFunction(a)?this.each(function(b){var c=p(this),d=c.html();c.replaceWith(a.call(this,b,d))}):(typeof a!="string"&&(a=p(a).detach()),this.each(function(){var b=this.nextSibling,c=this.parentNode;p(this).remove(),b?p(b).before(a):p(c).append(a)}))},detach:function(a){return this.remove(a,!0)},domManip:function(a,c,d){a=[].concat.apply([],a);var e,f,g,h,i=0,j=a[0],k=[],l=this.length;if(!p.support.checkClone&&l>1&&typeof j=="string"&&bw.test(j))return this.each(function(){p(this).domManip(a,c,d)});if(p.isFunction(j))return this.each(function(e){var f=p(this);a[0]=j.call(this,e,c?f.html():b),f.domManip(a,c,d)});if(this[0]){e=p.buildFragment(a,this,k),g=e.fragment,f=g.firstChild,g.childNodes.length===1&&(g=f);if(f){c=c&&p.nodeName(f,"tr");for(h=e.cacheable||l-1;i<l;i++)d.call(c&&p.nodeName(this[i],"table")?bC(this[i],"tbody"):this[i],i===h?g:p.clone(g,!0,!0))}g=f=null,k.length&&p.each(k,function(a,b){b.src?p.ajax?p.ajax({url:b.src,type:"GET",dataType:"script",async:!1,global:!1,"throws":!0}):p.error("no ajax"):p.globalEval((b.text||b.textContent||b.innerHTML||"").replace(by,"")),b.parentNode&&b.parentNode.removeChild(b)})}return this}}),p.buildFragment=function(a,c,d){var f,g,h,i=a[0];return c=c||e,c=(c[0]||c).ownerDocument||c[0]||c,typeof c.createDocumentFragment=="undefined"&&(c=e),a.length===1&&typeof i=="string"&&i.length<512&&c===e&&i.charAt(0)==="<"&&!bt.test(i)&&(p.support.checkClone||!bw.test(i))&&(p.support.html5Clone||!bu.test(i))&&(g=!0,f=p.fragments[i],h=f!==b),f||(f=c.createDocumentFragment(),p.clean(a,c,f,d),g&&(p.fragments[i]=h&&f)),{fragment:f,cacheable:g}},p.fragments={},p.each({appendTo:"append",prependTo:"prepend",insertBefore:"before",insertAfter:"after",replaceAll:"replaceWith"},function(a,b){p.fn[a]=function(c){var d,e=0,f=[],g=p(c),h=g.length,i=this.length===1&&this[0].parentNode;if((i==null||i&&i.nodeType===11&&i.childNodes.length===1)&&h===1)return g[b](this[0]),this;for(;e<h;e++)d=(e>0?this.clone(!0):this).get(),p(g[e])[b](d),f=f.concat(d);return this.pushStack(f,a,g.selector)}}),p.extend({clone:function(a,b,c){var d,e,f,g;p.support.html5Clone||p.isXMLDoc(a)||!bu.test("<"+a.nodeName+">")?g=a.cloneNode(!0):(bB.innerHTML=a.outerHTML,bB.removeChild(g=bB.firstChild));if((!p.support.noCloneEvent||!p.support.noCloneChecked)&&(a.nodeType===1||a.nodeType===11)&&!p.isXMLDoc(a)){bE(a,g),d=bF(a),e=bF(g);for(f=0;d[f];++f)e[f]&&bE(d[f],e[f])}if(b){bD(a,g);if(c){d=bF(a),e=bF(g);for(f=0;d[f];++f)bD(d[f],e[f])}}return d=e=null,g},clean:function(a,b,c,d){var f,g,h,i,j,k,l,m,n,o,q,r,s=0,t=[];if(!b||typeof b.createDocumentFragment=="undefined")b=e;for(g=b===e&&bA;(h=a[s])!=null;s++){typeof h=="number"&&(h+="");if(!h)continue;if(typeof h=="string")if(!br.test(h))h=b.createTextNode(h);else{g=g||bk(b),l=l||g.appendChild(b.createElement("div")),h=h.replace(bo,"<$1></$2>"),i=(bp.exec(h)||["",""])[1].toLowerCase(),j=bz[i]||bz._default,k=j[0],l.innerHTML=j[1]+h+j[2];while(k--)l=l.lastChild;if(!p.support.tbody){m=bq.test(h),n=i==="table"&&!m?l.firstChild&&l.firstChild.childNodes:j[1]==="<table>"&&!m?l.childNodes:[];for(f=n.length-1;f>=0;--f)p.nodeName(n[f],"tbody")&&!n[f].childNodes.length&&n[f].parentNode.removeChild(n[f])}!p.support.leadingWhitespace&&bn.test(h)&&l.insertBefore(b.createTextNode(bn.exec(h)[0]),l.firstChild),h=l.childNodes,l=g.lastChild}h.nodeType?t.push(h):t=p.merge(t,h)}l&&(g.removeChild(l),h=l=g=null);if(!p.support.appendChecked)for(s=0;(h=t[s])!=null;s++)p.nodeName(h,"input")?bG(h):typeof h.getElementsByTagName!="undefined"&&p.grep(h.getElementsByTagName("input"),bG);if(c){q=function(a){if(!a.type||bx.test(a.type))return d?d.push(a.parentNode?a.parentNode.removeChild(a):a):c.appendChild(a)};for(s=0;(h=t[s])!=null;s++)if(!p.nodeName(h,"script")||!q(h))c.appendChild(h),typeof h.getElementsByTagName!="undefined"&&(r=p.grep(p.merge([],h.getElementsByTagName("script")),q),t.splice.apply(t,[s+1,0].concat(r)),s+=r.length)}return t},cleanData:function(a,b){var c,d,e,f,g=0,h=p.expando,i=p.cache,j=p.support.deleteExpando,k=p.event.special;for(;(e=a[g])!=null;g++)if(b||p.acceptData(e)){d=e[h],c=d&&i[d];if(c){if(c.events)for(f in c.events)k[f]?p.event.remove(e,f):p.removeEvent(e,f,c.handle);i[d]&&(delete i[d],j?delete e[h]:e.removeAttribute?e.removeAttribute(h):e[h]=null,p.deletedIds.push(d))}}}}),function(){var a,b;p.uaMatch=function(a){a=a.toLowerCase();var b=/(chrome)[ \/]([\w.]+)/.exec(a)||/(webkit)[ \/]([\w.]+)/.exec(a)||/(opera)(?:.*version|)[ \/]([\w.]+)/.exec(a)||/(msie) ([\w.]+)/.exec(a)||a.indexOf("compatible")<0&&/(mozilla)(?:.*? rv:([\w.]+)|)/.exec(a)||[];return{browser:b[1]||"",version:b[2]||"0"}},a=p.uaMatch(g.userAgent),b={},a.browser&&(b[a.browser]=!0,b.version=a.version),b.webkit&&(b.safari=!0),p.browser=b,p.sub=function(){function a(b,c){return new a.fn.init(b,c)}p.extend(!0,a,this),a.superclass=this,a.fn=a.prototype=this(),a.fn.constructor=a,a.sub=this.sub,a.fn.init=function c(c,d){return d&&d instanceof p&&!(d instanceof a)&&(d=a(d)),p.fn.init.call(this,c,d,b)},a.fn.init.prototype=a.fn;var b=a(e);return a}}();var bH,bI,bJ,bK=/alpha\([^)]*\)/i,bL=/opacity=([^)]*)/,bM=/^(top|right|bottom|left)$/,bN=/^margin/,bO=new RegExp("^("+q+")(.*)$","i"),bP=new RegExp("^("+q+")(?!px)[a-z%]+$","i"),bQ=new RegExp("^([-+])=("+q+")","i"),bR={},bS={position:"absolute",visibility:"hidden",display:"block"},bT={letterSpacing:0,fontWeight:400,lineHeight:1},bU=["Top","Right","Bottom","Left"],bV=["Webkit","O","Moz","ms"],bW=p.fn.toggle;p.fn.extend({css:function(a,c){return p.access(this,function(a,c,d){return d!==b?p.style(a,c,d):p.css(a,c)},a,c,arguments.length>1)},show:function(){return bZ(this,!0)},hide:function(){return bZ(this)},toggle:function(a,b){var c=typeof a=="boolean";return p.isFunction(a)&&p.isFunction(b)?bW.apply(this,arguments):this.each(function(){(c?a:bY(this))?p(this).show():p(this).hide()})}}),p.extend({cssHooks:{opacity:{get:function(a,b){if(b){var c=bH(a,"opacity");return c===""?"1":c}}}},cssNumber:{fillOpacity:!0,fontWeight:!0,lineHeight:!0,opacity:!0,orphans:!0,widows:!0,zIndex:!0,zoom:!0},cssProps:{"float":p.support.cssFloat?"cssFloat":"styleFloat"},style:function(a,c,d,e){if(!a||a.nodeType===3||a.nodeType===8||!a.style)return;var f,g,h,i=p.camelCase(c),j=a.style;c=p.cssProps[i]||(p.cssProps[i]=bX(j,i)),h=p.cssHooks[c]||p.cssHooks[i];if(d===b)return h&&"get"in h&&(f=h.get(a,!1,e))!==b?f:j[c];g=typeof d,g==="string"&&(f=bQ.exec(d))&&(d=(f[1]+1)*f[2]+parseFloat(p.css(a,c)),g="number");if(d==null||g==="number"&&isNaN(d))return;g==="number"&&!p.cssNumber[i]&&(d+="px");if(!h||!("set"in h)||(d=h.set(a,d,e))!==b)try{j[c]=d}catch(k){}},css:function(a,c,d,e){var f,g,h,i=p.camelCase(c);return c=p.cssProps[i]||(p.cssProps[i]=bX(a.style,i)),h=p.cssHooks[c]||p.cssHooks[i],h&&"get"in h&&(f=h.get(a,!0,e)),f===b&&(f=bH(a,c)),f==="normal"&&c in bT&&(f=bT[c]),d||e!==b?(g=parseFloat(f),d||p.isNumeric(g)?g||0:f):f},swap:function(a,b,c){var d,e,f={};for(e in b)f[e]=a.style[e],a.style[e]=b[e];d=c.call(a);for(e in b)a.style[e]=f[e];return d}}),a.getComputedStyle?bH=function(a,b){var c,d,e,f,g=getComputedStyle(a,null),h=a.style;return g&&(c=g[b],c===""&&!p.contains(a.ownerDocument.documentElement,a)&&(c=p.style(a,b)),bP.test(c)&&bN.test(b)&&(d=h.width,e=h.minWidth,f=h.maxWidth,h.minWidth=h.maxWidth=h.width=c,c=g.width,h.width=d,h.minWidth=e,h.maxWidth=f)),c}:e.documentElement.currentStyle&&(bH=function(a,b){var c,d,e=a.currentStyle&&a.currentStyle[b],f=a.style;return e==null&&f&&f[b]&&(e=f[b]),bP.test(e)&&!bM.test(b)&&(c=f.left,d=a.runtimeStyle&&a.runtimeStyle.left,d&&(a.runtimeStyle.left=a.currentStyle.left),f.left=b==="fontSize"?"1em":e,e=f.pixelLeft+"px",f.left=c,d&&(a.runtimeStyle.left=d)),e===""?"auto":e}),p.each(["height","width"],function(a,b){p.cssHooks[b]={get:function(a,c,d){if(c)return a.offsetWidth!==0||bH(a,"display")!=="none"?ca(a,b,d):p.swap(a,bS,function(){return ca(a,b,d)})},set:function(a,c,d){return b$(a,c,d?b_(a,b,d,p.support.boxSizing&&p.css(a,"boxSizing")==="border-box"):0)}}}),p.support.opacity||(p.cssHooks.opacity={get:function(a,b){return bL.test((b&&a.currentStyle?a.currentStyle.filter:a.style.filter)||"")?.01*parseFloat(RegExp.$1)+"":b?"1":""},set:function(a,b){var c=a.style,d=a.currentStyle,e=p.isNumeric(b)?"alpha(opacity="+b*100+")":"",f=d&&d.filter||c.filter||"";c.zoom=1;if(b>=1&&p.trim(f.replace(bK,""))===""&&c.removeAttribute){c.removeAttribute("filter");if(d&&!d.filter)return}c.filter=bK.test(f)?f.replace(bK,e):f+" "+e}}),p(function(){p.support.reliableMarginRight||(p.cssHooks.marginRight={get:function(a,b){return p.swap(a,{display:"inline-block"},function(){if(b)return bH(a,"marginRight")})}}),!p.support.pixelPosition&&p.fn.position&&p.each(["top","left"],function(a,b){p.cssHooks[b]={get:function(a,c){if(c){var d=bH(a,b);return bP.test(d)?p(a).position()[b]+"px":d}}}})}),p.expr&&p.expr.filters&&(p.expr.filters.hidden=function(a){return a.offsetWidth===0&&a.offsetHeight===0||!p.support.reliableHiddenOffsets&&(a.style&&a.style.display||bH(a,"display"))==="none"},p.expr.filters.visible=function(a){return!p.expr.filters.hidden(a)}),p.each({margin:"",padding:"",border:"Width"},function(a,b){p.cssHooks[a+b]={expand:function(c){var d,e=typeof c=="string"?c.split(" "):[c],f={};for(d=0;d<4;d++)f[a+bU[d]+b]=e[d]||e[d-2]||e[0];return f}},bN.test(a)||(p.cssHooks[a+b].set=b$)});var cc=/%20/g,cd=/\[\]$/,ce=/\r?\n/g,cf=/^(?:color|date|datetime|datetime-local|email|hidden|month|number|password|range|search|tel|text|time|url|week)$/i,cg=/^(?:select|textarea)/i;p.fn.extend({serialize:function(){return p.param(this.serializeArray())},serializeArray:function(){return this.map(function(){return this.elements?p.makeArray(this.elements):this}).filter(function(){return this.name&&!this.disabled&&(this.checked||cg.test(this.nodeName)||cf.test(this.type))}).map(function(a,b){var c=p(this).val();return c==null?null:p.isArray(c)?p.map(c,function(a,c){return{name:b.name,value:a.replace(ce,"\r\n")}}):{name:b.name,value:c.replace(ce,"\r\n")}}).get()}}),p.param=function(a,c){var d,e=[],f=function(a,b){b=p.isFunction(b)?b():b==null?"":b,e[e.length]=encodeURIComponent(a)+"="+encodeURIComponent(b)};c===b&&(c=p.ajaxSettings&&p.ajaxSettings.traditional);if(p.isArray(a)||a.jquery&&!p.isPlainObject(a))p.each(a,function(){f(this.name,this.value)});else for(d in a)ch(d,a[d],c,f);return e.join("&").replace(cc,"+")};var ci,cj,ck=/#.*$/,cl=/^(.*?):[ \t]*([^\r\n]*)\r?$/mg,cm=/^(?:about|app|app\-storage|.+\-extension|file|res|widget):$/,cn=/^(?:GET|HEAD)$/,co=/^\/\//,cp=/\?/,cq=/<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi,cr=/([?&])_=[^&]*/,cs=/^([\w\+\.\-]+:)(?:\/\/([^\/?#:]*)(?::(\d+)|)|)/,ct=p.fn.load,cu={},cv={},cw=["*/"]+["*"];try{ci=f.href}catch(cx){ci=e.createElement("a"),ci.href="",ci=ci.href}cj=cs.exec(ci.toLowerCase())||[],p.fn.load=function(a,c,d){if(typeof a!="string"&&ct)return ct.apply(this,arguments);if(!this.length)return this;var e,f,g,h=this,i=a.indexOf(" ");return i>=0&&(e=a.slice(i,a.length),a=a.slice(0,i)),p.isFunction(c)?(d=c,c=b):typeof c=="object"&&(f="POST"),p.ajax({url:a,type:f,dataType:"html",data:c,complete:function(a,b){d&&h.each(d,g||[a.responseText,b,a])}}).done(function(a){g=arguments,h.html(e?p("<div>").append(a.replace(cq,"")).find(e):a)}),this},p.each("ajaxStart ajaxStop ajaxComplete ajaxError ajaxSuccess ajaxSend".split(" "),function(a,b){p.fn[b]=function(a){return this.on(b,a)}}),p.each(["get","post"],function(a,c){p[c]=function(a,d,e,f){return p.isFunction(d)&&(f=f||e,e=d,d=b),p.ajax({type:c,url:a,data:d,success:e,dataType:f})}}),p.extend({getScript:function(a,c){return p.get(a,b,c,"script")},getJSON:function(a,b,c){return p.get(a,b,c,"json")},ajaxSetup:function(a,b){return b?cA(a,p.ajaxSettings):(b=a,a=p.ajaxSettings),cA(a,b),a},ajaxSettings:{url:ci,isLocal:cm.test(cj[1]),global:!0,type:"GET",contentType:"application/x-www-form-urlencoded; charset=UTF-8",processData:!0,async:!0,accepts:{xml:"application/xml, text/xml",html:"text/html",text:"text/plain",json:"application/json, text/javascript","*":cw},contents:{xml:/xml/,html:/html/,json:/json/},responseFields:{xml:"responseXML",text:"responseText"},converters:{"* text":a.String,"text html":!0,"text json":p.parseJSON,"text xml":p.parseXML},flatOptions:{context:!0,url:!0}},ajaxPrefilter:cy(cu),ajaxTransport:cy(cv),ajax:function(a,c){function y(a,c,f,i){var k,s,t,u,w,y=c;if(v===2)return;v=2,h&&clearTimeout(h),g=b,e=i||"",x.readyState=a>0?4:0,f&&(u=cB(l,x,f));if(a>=200&&a<300||a===304)l.ifModified&&(w=x.getResponseHeader("Last-Modified"),w&&(p.lastModified[d]=w),w=x.getResponseHeader("Etag"),w&&(p.etag[d]=w)),a===304?(y="notmodified",k=!0):(k=cC(l,u),y=k.state,s=k.data,t=k.error,k=!t);else{t=y;if(!y||a)y="error",a<0&&(a=0)}x.status=a,x.statusText=""+(c||y),k?o.resolveWith(m,[s,y,x]):o.rejectWith(m,[x,y,t]),x.statusCode(r),r=b,j&&n.trigger("ajax"+(k?"Success":"Error"),[x,l,k?s:t]),q.fireWith(m,[x,y]),j&&(n.trigger("ajaxComplete",[x,l]),--p.active||p.event.trigger("ajaxStop"))}typeof a=="object"&&(c=a,a=b),c=c||{};var d,e,f,g,h,i,j,k,l=p.ajaxSetup({},c),m=l.context||l,n=m!==l&&(m.nodeType||m instanceof p)?p(m):p.event,o=p.Deferred(),q=p.Callbacks("once memory"),r=l.statusCode||{},t={},u={},v=0,w="canceled",x={readyState:0,setRequestHeader:function(a,b){if(!v){var c=a.toLowerCase();a=u[c]=u[c]||a,t[a]=b}return this},getAllResponseHeaders:function(){return v===2?e:null},getResponseHeader:function(a){var c;if(v===2){if(!f){f={};while(c=cl.exec(e))f[c[1].toLowerCase()]=c[2]}c=f[a.toLowerCase()]}return c===b?null:c},overrideMimeType:function(a){return v||(l.mimeType=a),this},abort:function(a){return a=a||w,g&&g.abort(a),y(0,a),this}};o.promise(x),x.success=x.done,x.error=x.fail,x.complete=q.add,x.statusCode=function(a){if(a){var b;if(v<2)for(b in a)r[b]=[r[b],a[b]];else b=a[x.status],x.always(b)}return this},l.url=((a||l.url)+"").replace(ck,"").replace(co,cj[1]+"//"),l.dataTypes=p.trim(l.dataType||"*").toLowerCase().split(s),l.crossDomain==null&&(i=cs.exec(l.url.toLowerCase()),l.crossDomain=!(!i||i[1]==cj[1]&&i[2]==cj[2]&&(i[3]||(i[1]==="http:"?80:443))==(cj[3]||(cj[1]==="http:"?80:443)))),l.data&&l.processData&&typeof l.data!="string"&&(l.data=p.param(l.data,l.traditional)),cz(cu,l,c,x);if(v===2)return x;j=l.global,l.type=l.type.toUpperCase(),l.hasContent=!cn.test(l.type),j&&p.active++===0&&p.event.trigger("ajaxStart");if(!l.hasContent){l.data&&(l.url+=(cp.test(l.url)?"&":"?")+l.data,delete l.data),d=l.url;if(l.cache===!1){var z=p.now(),A=l.url.replace(cr,"$1_="+z);l.url=A+(A===l.url?(cp.test(l.url)?"&":"?")+"_="+z:"")}}(l.data&&l.hasContent&&l.contentType!==!1||c.contentType)&&x.setRequestHeader("Content-Type",l.contentType),l.ifModified&&(d=d||l.url,p.lastModified[d]&&x.setRequestHeader("If-Modified-Since",p.lastModified[d]),p.etag[d]&&x.setRequestHeader("If-None-Match",p.etag[d])),x.setRequestHeader("Accept",l.dataTypes[0]&&l.accepts[l.dataTypes[0]]?l.accepts[l.dataTypes[0]]+(l.dataTypes[0]!=="*"?", "+cw+"; q=0.01":""):l.accepts["*"]);for(k in l.headers)x.setRequestHeader(k,l.headers[k]);if(!l.beforeSend||l.beforeSend.call(m,x,l)!==!1&&v!==2){w="abort";for(k in{success:1,error:1,complete:1})x[k](l[k]);g=cz(cv,l,c,x);if(!g)y(-1,"No Transport");else{x.readyState=1,j&&n.trigger("ajaxSend",[x,l]),l.async&&l.timeout>0&&(h=setTimeout(function(){x.abort("timeout")},l.timeout));try{v=1,g.send(t,y)}catch(B){if(v<2)y(-1,B);else throw B}}return x}return x.abort()},active:0,lastModified:{},etag:{}});var cD=[],cE=/\?/,cF=/(=)\?(?=&|$)|\?\?/,cG=p.now();p.ajaxSetup({jsonp:"callback",jsonpCallback:function(){var a=cD.pop()||p.expando+"_"+cG++;return this[a]=!0,a}}),p.ajaxPrefilter("json jsonp",function(c,d,e){var f,g,h,i=c.data,j=c.url,k=c.jsonp!==!1,l=k&&cF.test(j),m=k&&!l&&typeof i=="string"&&!(c.contentType||"").indexOf("application/x-www-form-urlencoded")&&cF.test(i);if(c.dataTypes[0]==="jsonp"||l||m)return f=c.jsonpCallback=p.isFunction(c.jsonpCallback)?c.jsonpCallback():c.jsonpCallback,g=a[f],l?c.url=j.replace(cF,"$1"+f):m?c.data=i.replace(cF,"$1"+f):k&&(c.url+=(cE.test(j)?"&":"?")+c.jsonp+"="+f),c.converters["script json"]=function(){return h||p.error(f+" was not called"),h[0]},c.dataTypes[0]="json",a[f]=function(){h=arguments},e.always(function(){a[f]=g,c[f]&&(c.jsonpCallback=d.jsonpCallback,cD.push(f)),h&&p.isFunction(g)&&g(h[0]),h=g=b}),"script"}),p.ajaxSetup({accepts:{script:"text/javascript, application/javascript, application/ecmascript, application/x-ecmascript"},contents:{script:/javascript|ecmascript/},converters:{"text script":function(a){return p.globalEval(a),a}}}),p.ajaxPrefilter("script",function(a){a.cache===b&&(a.cache=!1),a.crossDomain&&(a.type="GET",a.global=!1)}),p.ajaxTransport("script",function(a){if(a.crossDomain){var c,d=e.head||e.getElementsByTagName("head")[0]||e.documentElement;return{send:function(f,g){c=e.createElement("script"),c.async="async",a.scriptCharset&&(c.charset=a.scriptCharset),c.src=a.url,c.onload=c.onreadystatechange=function(a,e){if(e||!c.readyState||/loaded|complete/.test(c.readyState))c.onload=c.onreadystatechange=null,d&&c.parentNode&&d.removeChild(c),c=b,e||g(200,"success")},d.insertBefore(c,d.firstChild)},abort:function(){c&&c.onload(0,1)}}}});var cH,cI=a.ActiveXObject?function(){for(var a in cH)cH[a](0,1)}:!1,cJ=0;p.ajaxSettings.xhr=a.ActiveXObject?function(){return!this.isLocal&&cK()||cL()}:cK,function(a){p.extend(p.support,{ajax:!!a,cors:!!a&&"withCredentials"in a})}(p.ajaxSettings.xhr()),p.support.ajax&&p.ajaxTransport(function(c){if(!c.crossDomain||p.support.cors){var d;return{send:function(e,f){var g,h,i=c.xhr();c.username?i.open(c.type,c.url,c.async,c.username,c.password):i.open(c.type,c.url,c.async);if(c.xhrFields)for(h in c.xhrFields)i[h]=c.xhrFields[h];c.mimeType&&i.overrideMimeType&&i.overrideMimeType(c.mimeType),!c.crossDomain&&!e["X-Requested-With"]&&(e["X-Requested-With"]="XMLHttpRequest");try{for(h in e)i.setRequestHeader(h,e[h])}catch(j){}i.send(c.hasContent&&c.data||null),d=function(a,e){var h,j,k,l,m;try{if(d&&(e||i.readyState===4)){d=b,g&&(i.onreadystatechange=p.noop,cI&&delete cH[g]);if(e)i.readyState!==4&&i.abort();else{h=i.status,k=i.getAllResponseHeaders(),l={},m=i.responseXML,m&&m.documentElement&&(l.xml=m);try{l.text=i.responseText}catch(a){}try{j=i.statusText}catch(n){j=""}!h&&c.isLocal&&!c.crossDomain?h=l.text?200:404:h===1223&&(h=204)}}}catch(o){e||f(-1,o)}l&&f(h,j,l,k)},c.async?i.readyState===4?setTimeout(d,0):(g=++cJ,cI&&(cH||(cH={},p(a).unload(cI)),cH[g]=d),i.onreadystatechange=d):d()},abort:function(){d&&d(0,1)}}}});var cM,cN,cO=/^(?:toggle|show|hide)$/,cP=new RegExp("^(?:([-+])=|)("+q+")([a-z%]*)$","i"),cQ=/queueHooks$/,cR=[cX],cS={"*":[function(a,b){var c,d,e,f=this.createTween(a,b),g=cP.exec(b),h=f.cur(),i=+h||0,j=1;if(g){c=+g[2],d=g[3]||(p.cssNumber[a]?"":"px");if(d!=="px"&&i){i=p.css(f.elem,a,!0)||c||1;do e=j=j||".5",i=i/j,p.style(f.elem,a,i+d),j=f.cur()/h;while(j!==1&&j!==e)}f.unit=d,f.start=i,f.end=g[1]?i+(g[1]+1)*c:c}return f}]};p.Animation=p.extend(cV,{tweener:function(a,b){p.isFunction(a)?(b=a,a=["*"]):a=a.split(" ");var c,d=0,e=a.length;for(;d<e;d++)c=a[d],cS[c]=cS[c]||[],cS[c].unshift(b)},prefilter:function(a,b){b?cR.unshift(a):cR.push(a)}}),p.Tween=cY,cY.prototype={constructor:cY,init:function(a,b,c,d,e,f){this.elem=a,this.prop=c,this.easing=e||"swing",this.options=b,this.start=this.now=this.cur(),this.end=d,this.unit=f||(p.cssNumber[c]?"":"px")},cur:function(){var a=cY.propHooks[this.prop];return a&&a.get?a.get(this):cY.propHooks._default.get(this)},run:function(a){var b,c=cY.propHooks[this.prop];return this.pos=b=p.easing[this.easing](a,this.options.duration*a,0,1,this.options.duration),this.now=(this.end-this.start)*b+this.start,this.options.step&&this.options.step.call(this.elem,this.now,this),c&&c.set?c.set(this):cY.propHooks._default.set(this),this}},cY.prototype.init.prototype=cY.prototype,cY.propHooks={_default:{get:function(a){var b;return a.elem[a.prop]==null||!!a.elem.style&&a.elem.style[a.prop]!=null?(b=p.css(a.elem,a.prop,!1,""),!b||b==="auto"?0:b):a.elem[a.prop]},set:function(a){p.fx.step[a.prop]?p.fx.step[a.prop](a):a.elem.style&&(a.elem.style[p.cssProps[a.prop]]!=null||p.cssHooks[a.prop])?p.style(a.elem,a.prop,a.now+a.unit):a.elem[a.prop]=a.now}}},cY.propHooks.scrollTop=cY.propHooks.scrollLeft={set:function(a){a.elem.nodeType&&a.elem.parentNode&&(a.elem[a.prop]=a.now)}},p.each(["toggle","show","hide"],function(a,b){var c=p.fn[b];p.fn[b]=function(d,e,f){return d==null||typeof d=="boolean"||!a&&p.isFunction(d)&&p.isFunction(e)?c.apply(this,arguments):this.animate(cZ(b,!0),d,e,f)}}),p.fn.extend({fadeTo:function(a,b,c,d){return this.filter(bY).css("opacity",0).show().end().animate({opacity:b},a,c,d)},animate:function(a,b,c,d){var e=p.isEmptyObject(a),f=p.speed(b,c,d),g=function(){var b=cV(this,p.extend({},a),f);e&&b.stop(!0)};return e||f.queue===!1?this.each(g):this.queue(f.queue,g)},stop:function(a,c,d){var e=function(a){var b=a.stop;delete a.stop,b(d)};return typeof a!="string"&&(d=c,c=a,a=b),c&&a!==!1&&this.queue(a||"fx",[]),this.each(function(){var b=!0,c=a!=null&&a+"queueHooks",f=p.timers,g=p._data(this);if(c)g[c]&&g[c].stop&&e(g[c]);else for(c in g)g[c]&&g[c].stop&&cQ.test(c)&&e(g[c]);for(c=f.length;c--;)f[c].elem===this&&(a==null||f[c].queue===a)&&(f[c].anim.stop(d),b=!1,f.splice(c,1));(b||!d)&&p.dequeue(this,a)})}}),p.each({slideDown:cZ("show"),slideUp:cZ("hide"),slideToggle:cZ("toggle"),fadeIn:{opacity:"show"},fadeOut:{opacity:"hide"},fadeToggle:{opacity:"toggle"}},function(a,b){p.fn[a]=function(a,c,d){return this.animate(b,a,c,d)}}),p.speed=function(a,b,c){var d=a&&typeof a=="object"?p.extend({},a):{complete:c||!c&&b||p.isFunction(a)&&a,duration:a,easing:c&&b||b&&!p.isFunction(b)&&b};d.duration=p.fx.off?0:typeof d.duration=="number"?d.duration:d.duration in p.fx.speeds?p.fx.speeds[d.duration]:p.fx.speeds._default;if(d.queue==null||d.queue===!0)d.queue="fx";return d.old=d.complete,d.complete=function(){p.isFunction(d.old)&&d.old.call(this),d.queue&&p.dequeue(this,d.queue)},d},p.easing={linear:function(a){return a},swing:function(a){return.5-Math.cos(a*Math.PI)/2}},p.timers=[],p.fx=cY.prototype.init,p.fx.tick=function(){var a,b=p.timers,c=0;for(;c<b.length;c++)a=b[c],!a()&&b[c]===a&&b.splice(c--,1);b.length||p.fx.stop()},p.fx.timer=function(a){a()&&p.timers.push(a)&&!cN&&(cN=setInterval(p.fx.tick,p.fx.interval))},p.fx.interval=13,p.fx.stop=function(){clearInterval(cN),cN=null},p.fx.speeds={slow:600,fast:200,_default:400},p.fx.step={},p.expr&&p.expr.filters&&(p.expr.filters.animated=function(a){return p.grep(p.timers,function(b){return a===b.elem}).length});var c$=/^(?:body|html)$/i;p.fn.offset=function(a){if(arguments.length)return a===b?this:this.each(function(b){p.offset.setOffset(this,a,b)});var c,d,e,f,g,h,i,j,k,l,m=this[0],n=m&&m.ownerDocument;if(!n)return;return(e=n.body)===m?p.offset.bodyOffset(m):(d=n.documentElement,p.contains(d,m)?(c=m.getBoundingClientRect(),f=c_(n),g=d.clientTop||e.clientTop||0,h=d.clientLeft||e.clientLeft||0,i=f.pageYOffset||d.scrollTop,j=f.pageXOffset||d.scrollLeft,k=c.top+i-g,l=c.left+j-h,{top:k,left:l}):{top:0,left:0})},p.offset={bodyOffset:function(a){var b=a.offsetTop,c=a.offsetLeft;return p.support.doesNotIncludeMarginInBodyOffset&&(b+=parseFloat(p.css(a,"marginTop"))||0,c+=parseFloat(p.css(a,"marginLeft"))||0),{top:b,left:c}},setOffset:function(a,b,c){var d=p.css(a,"position");d==="static"&&(a.style.position="relative");var e=p(a),f=e.offset(),g=p.css(a,"top"),h=p.css(a,"left"),i=(d==="absolute"||d==="fixed")&&p.inArray("auto",[g,h])>-1,j={},k={},l,m;i?(k=e.position(),l=k.top,m=k.left):(l=parseFloat(g)||0,m=parseFloat(h)||0),p.isFunction(b)&&(b=b.call(a,c,f)),b.top!=null&&(j.top=b.top-f.top+l),b.left!=null&&(j.left=b.left-f.left+m),"using"in b?b.using.call(a,j):e.css(j)}},p.fn.extend({position:function(){if(!this[0])return;var a=this[0],b=this.offsetParent(),c=this.offset(),d=c$.test(b[0].nodeName)?{top:0,left:0}:b.offset();return c.top-=parseFloat(p.css(a,"marginTop"))||0,c.left-=parseFloat(p.css(a,"marginLeft"))||0,d.top+=parseFloat(p.css(b[0],"borderTopWidth"))||0,d.left+=parseFloat(p.css(b[0],"borderLeftWidth"))||0,{top:c.top-d.top,left:c.left-d.left}},offsetParent:function(){return this.map(function(){var a=this.offsetParent||e.body;while(a&&!c$.test(a.nodeName)&&p.css(a,"position")==="static")a=a.offsetParent;return a||e.body})}}),p.each({scrollLeft:"pageXOffset",scrollTop:"pageYOffset"},function(a,c){var d=/Y/.test(c);p.fn[a]=function(e){return p.access(this,function(a,e,f){var g=c_(a);if(f===b)return g?c in g?g[c]:g.document.documentElement[e]:a[e];g?g.scrollTo(d?p(g).scrollLeft():f,d?f:p(g).scrollTop()):a[e]=f},a,e,arguments.length,null)}}),p.each({Height:"height",Width:"width"},function(a,c){p.each({padding:"inner"+a,content:c,"":"outer"+a},function(d,e){p.fn[e]=function(e,f){var g=arguments.length&&(d||typeof e!="boolean"),h=d||(e===!0||f===!0?"margin":"border");return p.access(this,function(c,d,e){var f;return p.isWindow(c)?c.document.documentElement["client"+a]:c.nodeType===9?(f=c.documentElement,Math.max(c.body["scroll"+a],f["scroll"+a],c.body["offset"+a],f["offset"+a],f["client"+a])):e===b?p.css(c,d,e,h):p.style(c,d,e,h)},c,g?e:b,g)}})}),a.jQuery=a.$=p,typeof define=="function"&&define.amd&&define.amd.jQuery&&define("jquery",[],function(){return p})})(window);
					/* jQuery Floating Scrollbar - v0.4 - 02/28/2011 */
					  (function ($) { var win = $(this), html = $('html'), elems = $([]), current, previous, scroller = $('<div id="floating-scrollbar"><div/></div>'), scrollerInner = scroller.children(); scroller.hide().css({ position: 'fixed', bottom: 0, height: '30px', overflowX: 'auto', overflowY: 'hidden' }).scroll(function () { current && current.scrollLeft(scroller.scrollLeft()) }); scrollerInner.css({ border: '1px solid #fff', opacity: 0.01 }); $.fn.floatingScrollbar = function (state) { if (state === false) { elems = elems.not(this); this.unbind('scroll', scrollCurrent); if (!elems.length) { scroller.detach(); win.unbind('resize scroll', update) } } else if (this.length) { if (!elems.length) { win.resize(update).scroll(update) } elems = elems.add(this) } update(); return this }; $.floatingScrollbarUpdate = update; function setState(state) { scroller.toggle(!!state) } function scrollCurrent() { current && scroller.scrollLeft(current.scrollLeft()) } function update() { previous = current; current = null; elems.each(function () { var elem = $(this), top = elem.offset().top, bottom = top + elem.height(), viewportBottom = win.scrollTop() + win.height(), topOffset = 30; if (top + topOffset < viewportBottom && bottom > viewportBottom) { current = elem; return false } }); if (!current) { setState(); return } var scroll = current.scrollLeft(), scrollMax = current.scrollLeft(90019001).scrollLeft(), widthOuter = current.innerWidth(), widthInner = widthOuter + scrollMax; current.scrollLeft(scroll); if (widthInner <= widthOuter) { setState(); return } setState(true); if (!previous || previous[0] !== current[0]) { previous && previous.unbind('scroll', scrollCurrent); current.scroll(scrollCurrent).after(scroller) } scroller.css({ left: current.offset().left - win.scrollLeft(), width: widthOuter }).scrollLeft(scroll); scrollerInner.width(widthInner) } })(jQuery); $(function () { $('.sh .highlight, .sample').floatingScrollbar() })
					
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
							
							}
							else{
								$('.print-toggle').addClass('hide-block-in-print');
								$('#print-version-all').removeClass("show-version");
								$('#print-version-all').addClass('hide-block-in-print');
								$('#print-version-part').addClass("show-version");			
							}
						}
						else{
							$('#print-all').attr ( "checked" , false );
							$('.print-toggle').addClass('hide-block-in-print');
							$('#print-version-all').addClass('hide-block-in-print');
							$('#print-version-all').removeClass("show-version");
							$('#print-version-part').addClass("show-version");
							
							if($('#print-'+opt).is(':checked')){
								$('#'+opt+'-block').removeClass('hide-block-in-print');	
							}
							else{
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
					function show_find(){
						$('.leid-checkbox').attr('checked' , true);
						$(".finding-openable").removeClass( "obj-finding" );
						$(".table-cell-cover").css('display' , 'none');
					}

					function hide_find(){
						$('.leid-checkbox').attr('checked' , false);
						$(".finding-openable").addClass( "obj-finding" );
						$(".table-cell-cover").css('display' , 'block');	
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
									show_find();
									
								}else{
									$(this).text($text[0]);
									hide_find();
								}
						});		
					});					
					/*objektiivse leiu tabeli skript:LÕPP*/
					]]></xsl:text>
				</script>
				<style type="text/css">
					<!-- Taavi 20.03.2015 : MANTIS 2971 - lisada rida .text-content {white-space:pre-line;} -->				
					.text-content {white-space:pre-line;}
					<!-- Üldine epikriisi stiil:ALGUS -->
					*{
						box-sizing:border-box;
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
						padding:20px 0 10px 0 ;
					}

					.code{
						color: #cdcdcd;
						font-size: 34px;
						font-weight: bold;
						padding: 0;
					}			

					.gray-color {
						color: #cdcdcd;
					}

					h3{
						font-size: 16px;
						padding: 10px 0;
					}


					ul, li{
						list-style: none;
					}

					table {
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

					a, a:visited {
						color: #0094bb;
						cursor: pointer;
						-webkit-touch-callout: none;
						-webkit-user-select: none;
						-khtml-user-select: none;
						-moz-user-select: none;
						-ms-user-select: none;
						user-select: none;						
					}

					a:hover {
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

					.nonselectable {
						-webkit-touch-callout: none;
						-webkit-user-select: none;
						-khtml-user-select: none;
						-moz-user-select: none;
						-ms-user-select: none;
						user-select: none;
					}
					/*lõpp : Vaaria*/
					#whole-Page-Wrapper{
						width:100%;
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
						bottom: 170px;
						overflow-y: auto;
						position: absolute;
						top: 0;
						width:127px;
					}

					#menu-list{
						padding: 15px 0 0 0;
						overflow: hidden;
						text-align: center;
						width:110px;
					}

					#menu-list li{
						margin: 10px 0;
					}

					.icon-container{
						background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6jGzhsAAAGsUlEQVR42tSZa2wUVRSA77x22wIt2y1QaAsqKaBBDKUgUKAUDI8IxJBCGkDQpFHRBLBijCRgVIKaaNEEg4g/KBFCgCAiRBGlFNqgUGkC0vDwSYhQaJfWwm5n5+U5dx6d3e4u7T5we9PTmbmZueebs+fec84dRtM00tsaH+sAhVOKRzOElBCGmQTHUdA1DM4z4MiBKETT2uD4N5jmEpyfhmM1XP9KDGPV153ssU4mGksDaBbDMC+CrGAIkw+Q8IeCI8LRdi8dHXSgGk3/B33aVTivAtlWX1vTnFBogM0EuA0IzLJsCsOwhGUBkmUNaFYHD8LWWVUKrakqUVWNXquq2oHgIO8AvCfu0OOnTl8OoJUA5oYjYTkE5ghrATOdVg4ydae1dVEpuEJUhYLjC7TAseLsqRM74wI9fkpxX7DkZwC3lEJyHOE4A9YObA7IMF3GsOswwXWLq0RREF7RX0JVd0H/S2dra+5GDQ3WHcBx7Hdg3QKO4wnHcwHWJUHA3W2Wb9usrsggioxWP6co6hyw+u0eQyMwz3N1AJzP8QAM0GhlNgbYcPAqiqJDKzIFvyrLSlE48JDQANxXEARYi5ixvNAJzMQJNhS8ZgOXJRl7GyRJmgbgXVyFDTWIw+HYbgHziQU25wEKnS+gD/Wifp2ja+sCPWFayXJ46zITmLP7cAIbhQY9qM8ERw7kiegecEOm0+n8AyMazwuWhbEtXVz62/y5s5ugP+zM9Xq93NEfjw/ctXf/8Fhekk5OcBVZltB32kRRfOTMyWpPyDCelpa6UZZVAOYDgAueGHP7+WVL1sHpMRA5nLL+GekpcF/JhYuNW89fbHRHC265ChhUlqQM5ILul7tAg5WzHA5nOV3WbD6Mb+3OdDXALftCKZg8Y5ahCXyNYe/Cs/smT5zwOljITWKApr5LwVWwuFIOfBvA2s0B0BnpGat9oijQddgANmd1a2vrjXAK6E9oThCMlPCS77/9Fka2e92FFP1+du+Bg4Ordu/JN4GptZEBeBRGFZAPutcHu0e5GekCLATQCiYLEfwvcOkipGjmrC0sx2/Rx4oMXPPtYeJ0OIRnyxbPqz5Zu+Pa9evplluZk5PjKJ8JTVePidNnjvaJHdlsiLBsBoAIi6wleoTDCSQTSfITv18kkhhZjIY/11dOp8Nj12UthcCFfMhpWXpY3tBFN27dorkEiXFpM0Mzg79AD8fyQ8PElQl0cMqFbjssb3Ap5uLU0gzLzAhl5SiIdYsbyZBqJkMRJPh5K+8OYW3gnGm5h+gXhycy4vXopYkWNmIipwV99543838HDih1Qi+DyGlBS37JQZIFOvzirXOa0OBJRnnHJCmvXhEhpwUNkUwjSW5oI+JqFnRKSorcG/Y7TE4K7XL19/YGaJOTQg9wu5tJsm80aQanCZ2TM+SyFlQ1JxUv3eAhJDcn55IF/djIEcdIsu/pAd+jI/N/sKDnzZ3z9YAsty+ZmZEPOe014p9PFo67nMzugXzIGVDYzp8753PIW9VQ4C2eOwMTDTax5Cmm2eNxB8cL5EEu5AtV2GZs+rDy/PGaU0Npimo8gPsQkI3JYoe4Eg4noC/uazpkcH2gAn9BEByreEEIqP4xY5xRPPXaurUVY+CyLbhyaVtWtvjTn87Wb/T6OgR72QPsPMux23HL2V6pxCfQmfkya8B2phNoNChqJeQygbvsewzNzd26ZFHpBXMlMbdvsdzBCh23FQSwBB9X0fc46A4AhWYDVgzkQa5IXwLay0oXvgnl/84zv5wbZN/5oZU5d5/SK5aEiGUCgNHKEwrHNSEPct1vW+z7tate2ZaXm9OOD9rBeWPbKu7CBe7Gol7UjxzI091d09QbN5u2Vqxbv6i5pSXtQS9xWW63t3LTu/sGZw9aCZe+bm1A4o3wwJrN7208kpczpP1BAqM+1Iv6QwF350tA/3/b2z/6YPMnT/9cr/t4YgNIQdMbr64+kt6v32vQ1RrVlwDTVUAqDhw6vKxq957hXp9PiDdwWmqqtGJJ2e8LF8z7Ei4rw1m4J9BmmwWRcc0XO3Y+Xl1bN0RRFDZWWIx0JVOK/il/bvkFd6br41CTLlZobP1AVsDkXLj/4KGHaupOZ8N5ahQTzVdcNOlm6TML/oLzA9BVFbysxRPaCvmYroDMbrx8ZWT9uQbXpStX02HFSfPcueP0dXTwMC5MAUZLhRIp0+USYWJ5R43IbyssGNsKqTAmP0dBvrFHukRD29vDIGMxLcegCpIN0sdYmVRj9/QmyDWQRpAGM1uLOhj1xg/6/wkwAMlsZvy4rOccAAAAAElFTkSuQmCC');
						background-repeat: no-repeat;
						background-position: center center;
						height: 45px;
						margin: 0 auto;
						width: 45px;
					}

					#menu-list li a:hover .icon-container { 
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
						bottom:0;
						height: 170px;
						position:fixed;
						text-align: center;
						width:110px;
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


					.print-close-btn,.print-close-btn:visited{
						color: #FFF;
						float: right;
						padding: 10px;
						text-decoration: none;
					}

					.print-close-btn:hover {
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
						display:none;
					}

					.show-cell-in-print{
						display: none;
					}

					/*LÕPP: peitmine*/
						

					/*ALGUS : CHECKBOX STIIL*/
					 label {
						display: inline;
					}


					 input[type="checkbox"] {
						margin-top: 10px;
						display: none;
						margin-top: 10px;
					}
					 
					input[type="checkbox"] + label{
						background-color: #fafafa;
						border: 1px solid #cacece;
						box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0px 0px 10px 0px rgba(0,0,0,0.05);
						padding: 9px;
						border-radius: 3px;
						display: inline-block;
						position: relative;
					}
					 
					input[type="checkbox"] + label:active,  input[type="checkbox"]:checked + label:active{
						box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0px 1px 3px rgba(0,0,0,0.1);
					}
					 
					input[type="checkbox"]:checked + label{
						background-color: #e9ecee;
						border: 1px solid #adb8c0;
						box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0px 15px 10px 12px rgba(0,0,0,0.05), inset 15px 10px 12px rgba(255,255,255,0.1);
						color: #99a1a7;
					}
					 
					 input[type="checkbox"]:checked + label:after{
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

					.white-table{
						background-color: #FFF;
						width: 100%;
					}

					.table-with-list-link{
						/*mozilla fix*/
						border: 1px solid #d5d9dc;
					}

					.white-table tr td, .white-table tr  th{
						
						border: 1px solid #d5d9dc;
						height: 44px;
						padding: 0 10px;
					}

					.white-table:not(#analysis-table) tr:not(.tr-open):not(.sub-header) td{
						padding: 10px 10px;
					}
					
					.white-table tr.sub-header td{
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

					.openable {
						display: none;
						font-size: 12px;
						line-height:16px;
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

					.shrinked-size {
						clear: both;
						float: none;
						margin-bottom: 20px;
					}
					.shrinked-size h2 {
						font-size: 12px;
						padding: 5px 0;
					}

					.shrinked-size h2.textMediumSize {
						font-size: 16px;
						padding: 5px 0;
					}
					.shrinked-size h2.textBiggerSize {
						font-size: 24px;
						padding: 5px 0;
					}

					.description-text{
						font-size: 16px;
						white-space:pre-line;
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
					}						
					<!-- Üldine epikriisi stiil:LÕPP -->
					<!-- Surma tabeli stiil:ALGUS -->
					#table-death {				
						background-color: #0094bb;
						border-radius: 20px;
						color: #ffffff;
						margin: 5px 0;
						width: 50%;
					}
					#table-death td {
						border: 4px solid #f2f2f2;
						font-size: 16px;
						height: 44px;
						padding-left: 15px;
						padding-right: 30px;
						vertical-align: middle;
					}					
					<!-- Surma tabeli stiil:LÕPP -->
					<!--Diagnoosi tabelis viimane lahter:ALGUS-->
					.diagnosis-table-last-cell{
						width: 106px;
					}
					
					<!--Diagnoosi tabelis viimane lahter:LÕPP-->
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
					.show-block{
						display: block;
					}
				</style>
				<style type="text/css" media="print">
					<!-- Üldine prindi stiil:ALGUS -->
						@page{
							size: auto; 
						}
						*{
							background-color:transparent;
						}
						body{
							background-image: none;
						}

						thead {
							display: table-header-group;
							page-break-before: avoid !important;
							page-break-inside: avoid !important;
							page-break-after: avoid !important;
						}

						hr, h1, h2 , td.subheader{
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

						td, tr, th{
							page-break-inside: avoid !important;
							position: static;
						}
						th{
							page-break-after: avoid !important;
						}

						hr{
							width: 100%;
							margin-top:20px;
							margin-bottom:20px;
							margin-left: auto;
							margin-right: auto;
						}

						#main-container {
							position: static;
							display: block !important;
							width: 1024px;
						}

						.data-block{
							width: 1024px;
							padding: 10px 0;
							
						}

						.print-together{
							page-break-inside: avoid!important;
						}


						#side-bar,.hide-in-print{
							display:none !important;
						}

						#print-select{
							display: none !important;
						}

						.show-in-print{
							display:block !important;
						}

						.show-version{
							display:block !important;
						}

						.hide-block-in-print{
							display: none !important;
						}
						.show-cell-in-print{
							display:table-cell !important;
						}
						.show-text-in-print{
							display:inline;
						}									
					<!-- Üldine prindi stiil:LÕPP -->
					<!-- Analüüsi tabeli prindi stiil:ALGUS -->
					#analysis-table-container{
						padding: 1px;
						overflow: hidden;
						margin-left: 0!important; 
						width: 100%!important;
					}

					#analysis-table{
					position: static;
						width: 100%!important;
					}


					#analysis-table td:nth-child(1),#analysis-table th:nth-child(1){
						 display:none;
						 position:static;

					}
					 
					#analysis-table td:nth-child(4),#analysis-table th:nth-child(4){
						display:table-cell;
						position:static;
					}

					#analysis-table td:nth-child(3),#analysis-table th:nth-child(3){
						display:table-cell;
						position:static;
					}

					#analysis-table td:nth-child(2),#analysis-table th:nth-child(2),#analysis-table td:nth-child(3),#analysis-table th:nth-child(3){
						position:static;
					}

					#analysis-table thead tr td{
						 display:none!important;
					}

					.show-col-in-print{
						display:table-cell !important;
					}

					.show-row-in-print{
						display:table-row !important;
					}

					.hide-col-in-print{
						display:none !important;
					}

					.hide-row-in-print{
						display:none !important;
					}					
					
					<!-- Analüüsi tabeli prindi stiil:LÕPP -->
					<!-- Objektiivse leiu tabeli prindi stiil:ALGUS -->	
					.finding-openable{	
						height: auto;
						position: static;
						overflow:hidden;
					}					
					<!-- Objektiivse leiu tabeli prindi stiil:LÕPP -->
				</style>
			</head>
			<body>
				<div id="whole-Page-Wrapper">
					<!-- sidebar and print menu -->
					<xsl:call-template name="Print"/>
					<!-- content -->
					<div id="main-container">
						<!-- päis-->
						<xsl:call-template name="PrintPäis"/>
						<xsl:call-template name="Päis"/>
						<xsl:call-template name="LõplikKliinilineDiagnoos"/>
						<xsl:call-template name="Anamnees"/>
						<xsl:call-template name="Telemeditsiin"/>
						<xsl:call-template name="Ravimid"/>
						<xsl:call-template name="Ravisoovitused"/>
						<xsl:call-template name="Allergia"/>
						<xsl:call-template name="ObjektiivneLeid"/>
						<xsl:call-template name="UuringudJaProtseduurid"/>
						<xsl:call-template name="Operatsioonid"/>
						<xsl:call-template name="Koloskoopia"/>
						<xsl:call-template name="RadioloogiaUuringud"/>
						<xsl:call-template name="PatoloogiaUuringud"/>
						<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
							<xsl:choose>
								<xsl:when test="$documentVersion &lt; 5">
									<xsl:call-template name="AnalüüsidVana"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:call-template name="Analüüsid"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:if>
						<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']">
							<xsl:choose>
								<xsl:when test="$documentVersion &lt; 8">
									<xsl:call-template name="ImmuniseerimineVana"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:call-template name="Immuniseerimine"/>
									<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']/urn:entry/urn:procedure/urn:entryRelationship[urn:observation/urn:interpretationCode/@code='IMMEFF']">
										<xsl:call-template name="SideEffects"/>
									</xsl:if>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:if>
						<xsl:call-template name="Töökorraldus"/>
						<xsl:call-template name="VäljastatudDokumendid"/>
						<xsl:call-template name="TevislikuSeisundiKirjeldus"/>
						<xsl:call-template name="Raviarst"/>
						<xsl:call-template name="SuunatudEdasiRavile"/>
						<xsl:call-template name="Perearst"/>
						<xsl:call-template name="Patsient"/>
						<xsl:call-template name="DokumendiAndmed"/>
						<!-- /main-container -->
					</div>
					<!-- /whole-Page-Wrapper -->
				</div>
			</body>
		</html>
	</xsl:template>
	<!-- TEMPLATES -->
	<!-- tpl:Print -->
	<xsl:template name="Print">
		<div id="side-bar" class="hide-in-print">
			<div id="menu-list-container">
				<ul id="menu-list">
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
						<li>
							<a href="#part-diagnoos">
								<div class="icon-container"/>
								<span class="menu-text">Diagnoos</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='AMBS']">
						<li>
							<a href="#part-kulg">
								<div class="icon-container"/>
								<span class="menu-text">Haiguse kulg</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DRUG']">
						<li>
							<a href="#part-ravimid">
								<div class="icon-container"/>
								<span class="menu-text">Ravimid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ALL']">
						<li>
							<a href="#part-allergiad">
								<div class="icon-container">
								</div>
								<span class="menu-text">Allergiad</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']">
						<li>
							<a href="#part-leid">
								<div class="icon-container"/>
								<span class="menu-text">Objektiivne leid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
						<li>
							<a href="#part-uuringud">
								<div class="icon-container"/>
								<span class="menu-text">Uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
						<li>
							<a href="#part-operatsioonid">
								<div class="icon-container"/>
								<span class="menu-text">Operatsioonid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='KOLO']">
						<li>
							<a href="#part-koloskoopiauuringud">
								<div class="icon-container"/>
								<span class="menu-text">Koloskoopia uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
						<li>
							<a href="#part-radioloogiauuringud">
								<div class="icon-container"/>
								<span class="menu-text">Radioloogilised uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
						<li>
							<a href="#part-patoloogiauuringud">
								<div class="icon-container"/>
								<span class="menu-text">Patoloogia uuringud</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
						<li>
							<a href="#part-analyysid">
								<div class="icon-container"/>
								<span class="menu-text">Analüüsid</span>
							</a>
						</li>
					</xsl:if>
					<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']">
						<li>
							<a href="#part-imm">
								<div class="icon-container"/>
								<span class="menu-text">Immuniseerimine</span>
							</a>
						</li>
					</xsl:if>
				</ul>
			</div>
			<div id="side-bar-footer">
				<img class="menu-image pointer-image" onclick="showPrintOptions()" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi"/>
				<p class="menu-text">Print</p>
				<img class="menu-image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADEAAAAwCAYAAAC4wJK5AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5NDE0ODVDNTYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5NDE0ODVDNDYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="logo"/>
				<p class="menu-text">E-TERVIS</p>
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
					Kõik
				</td>
				</tr>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-diagnosis" onChange="checkOptions('diagnosis')" checked="checked" value="diagnosis"/>
							<label for="print-diagnosis" class="nonselectable"/>
							Diagnoos
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DRUG']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-medication" onChange="checkOptions('medication')" checked="checked" value="medication"/>
							<label for="print-medication" class="nonselectable"/> 
							Ravimid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-finding" onChange="checkOptions('finding')" checked="checked" value="finding"/>
							<label for="print-finding" class="nonselectable"/> 
							Objektiivne leid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-procedures" onChange="checkOptions('procedures')" checked="checked" value="procedures"/>
							<label for="print-procedures" class="nonselectable"/> 
							Uuringud ja protseduurid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-operations" onChange="checkOptions('operations')" checked="checked" value="operations"/>
							<label for="print-operations" class="nonselectable"/> 
							Operatsioonid
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='KOLO']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-colposcopia" onChange="checkOptions('colposcopia')" checked="checked" value="colposcopia"/>
							<label for="print-colposcopia" class="nonselectable"/> 
							Koloskoopia uuringud
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-radiology" onChange="checkOptions('radiology')" checked="checked" value="radiology"/>
							<label for="print-radiology" class="nonselectable"/>
							Radioloogilised uuringud
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-patology" onChange="checkOptions('patology')" checked="checked" value="patology"/>
							<label for="print-patology" class="nonselectable"/> 
							Patoloogia uuringud
						</td>
					</tr>
				</xsl:if>
				<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
					<tr>
						<td>
							<input type="checkbox" class="print-checkbox" id="print-analysis" onChange="checkOptions('analysis')" checked="checked" value="analysis"/>
							<label for="print-analysis" class="nonselectable"/> 
							Analüüsid
						</td>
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
	<xsl:template name="PrintPäis">
		<div id="print-version-part" class="data-block show-only-in-print">
			<p>
				<b>Digiloo haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Väljavõte ambulatoorsest epikriisit nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
			</p>
			<hr/>
		</div>
		<div id="print-version-all" class="data-block show-version hide-in-browser">
			<p>
				<b>Digiloo haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Ambulatoorne epikriis nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
			</p>
			<hr/>
		</div>
	</xsl:template>
	<!-- /tpl:PrintPäis -->
	<!-- tpl:Päis -->
	<xsl:template name="Päis">
		<xsl:variable name="encompassing" select="urn:componentOf/urn:encompassingEncounter"/>
		<xsl:variable name="entity" select="$encompassing/urn:encounterParticipant/urn:assignedEntity"/>
		<xsl:variable name="encounter" select="$encompassing/ext:encounter"/>
		<xsl:variable name="patientRole" select="urn:recordTarget/urn:patientRole"/>
		<!-- Patsient -->
		<div class="data-block">
			<table id="top-small-table" class="right small-table">
				<xsl:for-each select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name">
					<tr>
						<td>
							<b>Viibis ravil: </b>
							<xsl:value-of select="."/>
						</td>
					</tr>
				</xsl:for-each>
				<tr>
					<td class="hide-in-print">
						<b>
							<a id="header-table-link" class="toggle-link" status_text="Kuva visiidid;Peida visiidid">Kuva visiidid</a>
						</b>
					</td>
				</tr>
				<xsl:for-each select="$encounter/ext:admissionReferralSourceCode">
					<tr>
						<td class="show-cell-in-print">
							<b>Saabumise viis:</b>
							<xsl:value-of select="@displayName"/>
						</td>
					</tr>
				</xsl:for-each>
				<!-- Suunamine -->
				<xsl:for-each select="$entity">
					<tr>
						<td>
							<b>Suunaja: </b>
							<xsl:call-template name="Nimi">
								<xsl:with-param name="nimi" select="urn:assignedPerson/urn:name"/>
							</xsl:call-template>
							<xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</xsl:for-each>
						</td>
					</tr>
					<tr>
						<td>
							<b>Eriala: </b>
							<xsl:value-of select="ext:asLicencedEntity/ext:id/@extension"/>
							<xsl:text> - </xsl:text>
							<xsl:value-of select="ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
						</td>
					</tr>
					<tr>
						<td class="show-cell-in-print">
							<b>Tervishoiuasutus: </b>
							<xsl:value-of select="urn:representedOrganization/urn:name"/>
							<xsl:for-each select="urn:representedOrganization/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.4')]">
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="urn:inFulfillmentOf/urn:order/urn:id">
					<tr>
						<td class="show-cell-in-print">
							<b>Saatekirja number: </b>
							<xsl:value-of select="@extension"/>
						</td>
					</tr>
				</xsl:for-each>
			</table>
			<h1>
				<xsl:call-template name="Nimi">
					<xsl:with-param name="nimi" select="$patientRole/urn:patient/urn:name"/>
				</xsl:call-template>
			</h1>
			<h2 class="code">
				<xsl:value-of select="$patientRole/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]/@extension"/>
			</h2>
			<h2>Algus: 
			<span class="blue-text">
					<xsl:call-template name="Kuupäev">
						<xsl:with-param name="kuupäev" select="$encompassing/urn:effectiveTime/urn:low/@value"/>
					</xsl:call-template>
				</span>
			ja lõpp: 
			<span class="blue-text">
					<xsl:call-template name="Kuupäev">
						<xsl:with-param name="kuupäev" select="$encompassing/urn:effectiveTime/urn:high/@value"/>
					</xsl:call-template>
				</span>
			</h2>
			<a id="show-all-hidden-link" class="right hide-in-print">
				<b class="toggle-link" status_text="Näita kõiki andmeid;Tagasi lühivaatesse">Näita kõiki andmeid</b>
			</a>
			<!-- /Patient data -->
						<!-- Death -->
			<!--uus versioon-->
			<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:entry[urn:observation/urn:code/@code='399753006' or urn:observation/urn:code/@code='15355001']">
				<hr class="hide-in-print"/>
				<table id="table-death">
					<tr>
						<td>
							<b>SURM</b>
						</td>
						<xsl:for-each select="urn:observation[urn:code/@code='399753006']/urn:effectiveTime">
							<td>
								<b>Surma aeg: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
						<xsl:for-each select="urn:observation[urn:code/@code='15355001']/urn:effectiveTime">
							<td>
								<b>Surnu leidmise aeg: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
					</tr>
				</table>
			</xsl:for-each>
			<!--vana versioon-->
			<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DEATH']">
				<hr class="hide-in-print"/>
				<table id="table-death">
					<tr>
						<td>
							<b>SURM</b>
						</td>
						<xsl:for-each select="/urn:entry/urn:act[urn:code/@code='DEATHDOC']/urn:entryRelationship/urn:act[urn:code/@code='DEATH']/urn:effectiveTime">
							<td>
								<b>Surma aeg: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
						<xsl:for-each select="/urn:entry/urn:act[urn:code/@code='DEATHDOC']/urn:reference/urn:externalDocument/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
							<td>
								<b>Teatise nr: </b>
								<xsl:value-of select="@extension"/>
							</td>
						</xsl:for-each>
						<xsl:for-each select="/urn:entry/urn:act[urn:code/@code='DEATHDOC']/urn:effectiveTime">
							<td>
								<b>Vormistamise kuupäev: </b>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="@value"/>
								</xsl:call-template>
							</td>
						</xsl:for-each>
					</tr>
				</table>
			</xsl:for-each>
			<!-- /Death -->
			<!-- Visits -->
			<xsl:variable name="visits" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='AMBS']"/>
			<div id="header-table" class="show-in-print print-toggle">
				<table class="white-table">
					<tr>
						<th>Visiidi kuupäev</th>
						<th>Pöördumise erakorralisus</th>
						<th>Tüüp</th>
						<th>Liik</th>
					</tr>
					<xsl:for-each select="$visits/urn:entry/urn:encounter">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="urn:priorityCode/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:code/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.32.1')]/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:code/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.30.2')]/@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
			<!-- /Visits -->
		</div>
	</xsl:template>
	<!-- /xsl:template:Päis -->
	<!-- tpl:START -->
	<xsl:template name="LõplikKliinilineDiagnoos">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
			<div id="diagnosis-block" class="data-block">
				<hr/>
				<a id="part-diagnoos" class="bookmarklink"/>
				<h2>Lõplik kliiniline diagnoos</h2>
				<table class="white-table no-bottom-margin">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']">
						<tr class="sub-header blue-text">
							<td colspan="3">Põhihaigus</td>
						</tr>
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th class="diagnosis-table-last-cell">Statistiline liik</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value">
							<tr>
								<td>
									<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
										<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
										<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
										<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
											<xsl:value-of select="urn:originalText"/>
										</xsl:if>
									</xsl:if>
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
					<xsl:with-param name="patomorphologyData" select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']"/>
				</xsl:call-template>
				<table class="white-table no-bottom-margin">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']">
						<tr class="sub-header blue-text">
							<td colspan="3">Põhihaiguse tüsistused</td>
						</tr>
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th class="diagnosis-table-last-cell">Statistiline liik</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']/urn:value">
							<tr>
								<td>
									<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
										<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
										<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
										<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
											<xsl:value-of select="urn:originalText"/>
										</xsl:if>
									</xsl:if>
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
				</table>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']">
					<xsl:choose>
						<xsl:when test="count(urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:entryRelationship) = 0">
							<table class="white-table no-bottom-margin">
								<tr class="sub-header blue-text">
									<td colspan="3">Kaasuvad haigused</td>
								</tr>
								<tr>
									<th>Kliiniline diagnoos</th>
									<th>RHK-10 kood ja nimetus</th>
									<th class="diagnosis-table-last-cell">Statistiline liik</th>
								</tr>
								<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value">
									<tr>
										<td>
											<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
												<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
												<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
												<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
													<xsl:value-of select="urn:originalText"/>
												</xsl:if>
											</xsl:if>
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
							</table>
						</xsl:when>
						<xsl:otherwise>
							<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value">
								<table class="white-table no-bottom-margin">
									<tr class="sub-header blue-text">
										<td colspan="3">Kaasuv haigus</td>
									</tr>
									<tr>
										<th>Kliiniline diagnoos</th>
										<th>RHK-10 kood ja nimetus</th>
										<th class="diagnosis-table-last-cell">Statistiline liik</th>
									</tr>
									<tr>
										<td>
											<xsl:if test="not(count(urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value/urn:originalText)=0)=true">
												<xsl:variable name="smallcase" select="'abcdefghijklmnopqrstuvwõäöüxyz'"/>
												<xsl:variable name="uppercase" select="'ABCDEFGHIJKLMNOPQRSTUVWÕÄÖÜXYZ'"/>
												<xsl:if test="translate(translate(urn:originalText, ' ', ''), $smallcase, $uppercase) != translate(translate(@displayName, ' ', ''), $smallcase, $uppercase)">
													<xsl:value-of select="urn:originalText"/>
												</xsl:if>
											</xsl:if>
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
								</table>
								<xsl:call-template name="patomorphologyTable">
									<xsl:with-param name="patomorphologyData" select="../../urn:observation[urn:interpretationCode/@code='BY_ILLNESS']"/>
								</xsl:call-template>
							</xsl:for-each>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:if>
				<table class="white-table no-bottom-margin">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']">
						<tr class="sub-header blue-text">
							<td colspan="3">Välispõhjus</td>
						</tr>
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th class="diagnosis-table-last-cell">Statistiline liik</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']/urn:value">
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
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
					<xsl:variable name="showKliinilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
					<xsl:variable name="showKliinilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
					<xsl:variable name="showPatoloogilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
					<xsl:variable name="showPatoloogilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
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
									<th>Kliiniline staadium</th>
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
							<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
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
										<xsl:value-of select="urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/>
									</td>
								</tr>
							</xsl:for-each>
						</tbody>
					</table>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="patomorphologyTable">
		<xsl:param name="patomorphologyData"/>
		<xsl:for-each select="$patomorphologyData">
			<xsl:variable name="totalMainDiferentseerumiseAste" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')])"/>
			<xsl:variable name="totalMainPahaloomuliseKasvajaLevik" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[urn:qualifier])"/>
			<xsl:variable name="totalMainResiduaaltuumor" select="count(urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon1" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[@negationInd = 'true'])"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon2" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation)"/>
			<xsl:variable name="totalMainLümfovaskulaarneInvasioon" select="$totalMainLümfovaskulaarneInvasioon2 - $totalMainLümfovaskulaarneInvasioon1"/>
			<xsl:variable name="totalMainStaadium" select="count(urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')])"/>
			<xsl:variable name="totalCells" select="$totalMainDiferentseerumiseAste + $totalMainPahaloomuliseKasvajaLevik + $totalMainResiduaaltuumor + $totalMainLümfovaskulaarneInvasioon + $totalMainStaadium"/>
			<xsl:if test="$totalCells != 0">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header">
						<td colspan="5">Kasvaja andmed</td>
					</tr>
					<tr>
						<xsl:if test="$totalMainPahaloomuliseKasvajaLevik != 0">
							<th>Pahaloomulise kasvaja levik</th>
						</xsl:if>
						<xsl:if test="$totalMainStaadium != 0">
							<th>Staadium </th>
						</xsl:if>
						<xsl:if test="$totalMainDiferentseerumiseAste != 0">
							<th>Diferentseerumise aste</th>
						</xsl:if>
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<th>Residuaaltuumor</th>
						</xsl:if>
						<xsl:if test="$totalMainLümfovaskulaarneInvasioon != 0">
							<th>Lümfovaskulaarne invasioon</th>
						</xsl:if>
					</tr>
					<tr>
						<xsl:if test="$totalMainPahaloomuliseKasvajaLevik != 0">
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[urn:qualifier/urn:value]">
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
									<xsl:value-of select="@displayName"/>
									<xsl:text> </xsl:text>
								</xsl:for-each>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainStaadium != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.296.')]/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainDiferentseerumiseAste != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.42.')]/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainResiduaaltuumor != 0">
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/urn:value/@displayName"/>
							</td>
						</xsl:if>
						<xsl:if test="$totalMainLümfovaskulaarneInvasioon != 0">
							<xsl:choose>
								<xsl:when test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[urn:code[starts-with(@codeSystem, '2.16.840.1.113883.6.')]]/@negationInd = 'false'">
									<td>
										esineb lümfovaskulaarne invasioon
									</td>
								</xsl:when>
								<xsl:when test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code='TNM']/urn:entryRelationship/urn:observation[not(@negationInd)]">
									<td>
										esineb lümfovaskulaarne invasioon
									</td>
								</xsl:when>
								<xsl:otherwise>
									<td>
									</td>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:if>
					</tr>
				</table>
			</xsl:if>
			<xsl:if test="urn:entryRelationship/urn:observation[urn:interpretationCode/@code = 'PAT']">
				<table class="white-table no-bottom-margin">
					<tr class="sub-header">
						<td>Patomorfoloogiline diagnoos</td>
					</tr>
					<xsl:for-each select="$patomorphologyData/urn:entryRelationship[urn:observation/urn:interpretationCode/@code='PAT']">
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
	<xsl:template name="Anamnees">
		<xsl:variable name="anamnees" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANAM']/urn:text"/>
		<xsl:variable name="ravikokkuvõte" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUM']"/>
		<div class="data-block print-toggle">
			<a id="part-anamnees" class="bookmarklink"/>
			<hr/>
			<h3 class="top-margin">Anamnees</h3>
			<xsl:for-each select="$anamnees">
				<xsl:for-each select="urn:paragraph/urn:content">
					<p class="text-content">
						<xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
				<xsl:for-each select="urn:list/urn:item[@ID='ANA']/urn:content">
					<p class="text-content">
						<xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
				<a id="part-kulg" class="bookmarklink"/>
				<h3>Haiguse kulg/ravikokkuvõte</h3>
				<xsl:for-each select="urn:list/urn:item[@ID='CASE']/urn:content">
					<p class="text-content">
						<xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
			</xsl:for-each>
			<xsl:for-each select="$ravikokkuvõte">
				<xsl:for-each select="urn:text/urn:paragraph[@ID='SUMSUM']/urn:content">
					<p class="text-content">
						<xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
				<xsl:for-each select="urn:text/urn:list/urn:item[@ID='DRUG']/urn:content">
					<p class="show-in-print text-content">Ravimid - <xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
				<xsl:for-each select="urn:text/urn:list/urn:item[@ID='PRC']/urn:content">
					<p class="show-in-print text-content">Protseduurid - <xsl:copy-of select="node()"/>
					</p>
				</xsl:for-each>
			</xsl:for-each>
			<xsl:for-each select="$anamnees/urn:list/urn:item[@ID='DGN']/urn:content">
				<p class="text-content">
					<xsl:copy-of select="node()"/>
				</p>
			</xsl:for-each>
		</div>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Telemeditsiin">
		<xsl:variable name="telemed" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='TELCONSULT']"/>
		<xsl:if test="$telemed">
			<div id="tele-med-block" class="data-block print-toggle ">
				<hr/>
				<h2>Telemeditsiiniline konsultatsioon</h2>
				<div class="tele-med-table-container left w-50">
					<p class="telemed-text">
						<b>Telemeditsiinilisel konsultatsioonil osaleja</b>
					</p>
					<xsl:for-each select="$telemed/urn:entry">
						<table class="small-table">
							<tr>
								<td>
									<b>Nimi: </b>
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="urn:act/urn:performer/urn:assignedEntity/urn:assignedPerson/urn:name"/>
									</xsl:call-template>
								</td>
							</tr>
							<tr>
								<td>
									<b>Registrikood: </b>
									<xsl:value-of select="urn:act/urn:performer/urn:assignedEntity/urn:id/@extension"/>
								</td>
							</tr>
							<tr>
								<td>
									<b>Eriala: </b>
									<xsl:value-of select="urn:act/urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id/@extension"/> - <xsl:value-of select="urn:act/urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
								</td>
							</tr>
						</table>
					</xsl:for-each>
				</div>
				<div class="left w-50">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUM']/urn:text/urn:list/urn:item[@ID='TELCONSULT']">
						<p class="telemed-text">
							<b>
								<xsl:value-of select="urn:caption"/>
							</b>
						</p>
						<p class="text-content">
							<xsl:value-of select="urn:content"/>
						</p>
					</xsl:for-each>
				</div>
			</div>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Ravimid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DRUG']">
			<div id="medication-block" class="data-block">
				<hr/>
				<a id="part-ravimid" class="bookmarklink"/>
				<h2>Ravimid</h2>
				<table class="white-table no-bottom-margin">
					<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']">
						<xsl:if test="position()=1">
							<thead>
								<tr class="sub-header">
									<td colspan="3">Ravimid haiglas</td>
								</tr>
								<tr>
									<th>Toimeaine</th>
									<th>Ühekordne annus</th>
									<th>Manustamiskordi</th>
								</tr>
							</thead>
						</xsl:if>
						<tr>
							<td>
								<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
									<xsl:value-of select="@code"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:doseQuantity">
									<xsl:value-of select="@value"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="@unit"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:rateQuantity">
									<xsl:value-of select="@value"/>
									<xsl:text> x </xsl:text>
									<xsl:value-of select="@unit"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']">
						<xsl:if test="position()=1">
							<thead>
								<tr class="sub-header">
									<td colspan="3">Väljakirjutatud ravimid</td>
								</tr>
								<tr>
									<th>Toimeaine</th>
									<th>Ühekordne annus</th>
									<th>Manustamiskordi</th>
								</tr>
							</thead>
						</xsl:if>
						<tr>
							<td>
								<xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
									<xsl:value-of select="@code"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:doseQuantity">
									<xsl:value-of select="@value"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="@unit"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:rateQuantity">
									<xsl:value-of select="@value"/>
									<xsl:text> x </xsl:text>
									<xsl:value-of select="@unit"/>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Ravisoovitused">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR'] or urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']">
			<div class="data-block print-toggle">
				<hr/>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']">
					<table class="small-table right top-margin">
						<xsl:for-each select="urn:entry/urn:encounter/urn:effectiveTime">
							<tr>
								<td>
									<b>Tagasikutsumine: </b>
									<span class="blue-text">
										<b>
											<xsl:call-template name="Kuupäev">
												<xsl:with-param name="kuupäev" select="@value"/>
											</xsl:call-template>
										</b>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:text/urn:paragraph/urn:content">
							<tr>
								<td>
									<b>
										<xsl:value-of select="."/>
									</b>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:for-each>
				<h2>Ravisoovitused</h2>
				<table>
					<tr>
						<td>
							<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']">
								<xsl:for-each select="urn:text/urn:paragraph/urn:content">
									<p>
										<xsl:value-of select="."/>
									</p>
								</xsl:for-each>
							</xsl:for-each>
						</td>
					</tr>
				</table>
			</div>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Allergia">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ALL']">
			<div class="data-block print-toggle">
				<a id="part-allergiad" class="bookmarklink"/>
				<hr/>
				<h2>Allergia</h2>
				<table class="white-table">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Materjal / Ravim</th>
							<th>Diagnoos</th>
							<th>Kliiniline diagnoos</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:value-of select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:name"/>
							</td>
							<td>
								<xsl:value-of select="urn:value/@code"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="urn:value/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:value/urn:originalText"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="vanaObjektiivneLeid">
		<div id="finding-block" class="data-block">
			<a id="part-leid" class="bookmarklink"/>
			<hr/>
			<!-- section Objektiivne leid -->
			<h2>Objektiivne leid</h2>
			<xsl:variable name="leiud" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']"/>
			<xsl:choose>
				<xsl:when test="count($leiud/urn:text/urn:list) > 0">
					<table class="white-table no-bottom-margin">
						<xsl:for-each select="$leiud/urn:text/urn:list">
							<thead>
								<tr class="sub-header">
									<td colspan="2">
										<xsl:value-of select="urn:caption"/>
									</td>
								</tr>
								<tr>
									<th>Näitaja</th>
									<th>Tulem(id)</th>
								</tr>
							</thead>
							<xsl:for-each select="urn:item">
								<tr>
									<td>
										<xsl:value-of select="urn:caption"/>
									</td>
									<td>
										<xsl:for-each select="urn:content">
											<xsl:value-of select="current()"/>
											<br/>
										</xsl:for-each>
									</td>
								</tr>
							</xsl:for-each>
						</xsl:for-each>
					</table>
				</xsl:when>
				<xsl:otherwise>
					<xsl:for-each select="$leiud/urn:text/urn:paragraph/urn:content">
						<p>
							<xsl:copy-of select="node()"/>
						</p>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</div>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="ObjektiivneLeid">
		<xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']">
			<xsl:variable name="leiud" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']"/>
			<xsl:choose>
				<xsl:when test="urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.5.1' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.5.2' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.5.3'">
					<xsl:call-template name="vanaObjektiivneLeid"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:call-template name="uusObjektiivneLeid"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="uusObjektiivneLeid">
		<div id="finding-block" class="data-block">
			<a id="part-leid" class="bookmarklink"/>
			<hr/>
			<!-- section Objektiivne leid -->
			<h2>Objektiivne leid</h2>
			<xsl:variable name="leiud" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='OBJFIND']"/>
			<table class="white-table no-bottom-margin">
				<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='64049009']">
					<xsl:if test="position() = 1">
						<thead>
							<tr>
								<th>Kuupäev</th>
								<th>Üldseisund</th>
								<th>Üldseisundi kirjeldus</th>
								<th class="hide-in-print table-text-center">
									<xsl:if test="position() = 1">
										<a class="leid-list-link toggle-link" block_name="leid" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
									</xsl:if>
								</th>
							</tr>
						</thead>
					</xsl:if>
					<xsl:variable name="leiudYld" select="urn:entryRelationship/urn:observation[urn:code/@code='363789004']"/>
					<xsl:variable name="leiudNahk" select="urn:entryRelationship/urn:observation[urn:code/@code='364528001']"/>
					<xsl:variable name="leiudLimaskestad" select="urn:entryRelationship/urn:observation[urn:code/@code='364550000']"/>
					<xsl:variable name="leiudLymf" select="urn:entryRelationship/urn:observation[urn:code/@code='364108009']"/>
					<xsl:variable name="leiudKorvNinaNeel" select="urn:entryRelationship/urn:observation[urn:code/@code='363989006']"/>
					<xsl:variable name="leiudKilpnaare" select="urn:entryRelationship/urn:observation[urn:code/@code='364388004']"/>
					<xsl:variable name="leiudSilm" select="urn:entryRelationship/urn:observation[urn:code/@code='363926002']"/>
					<xsl:variable name="leiudSydaJaVeresoon" select="urn:entryRelationship/urn:observation[urn:code/@code='364066008']"/>
					<xsl:variable name="leiudHinga" select="urn:entryRelationship/urn:observation[urn:code/@code='364048003']"/>
					<xsl:variable name="leiudSeede" select="urn:entryRelationship/urn:observation[urn:code/@code='364142000']"/>
					<xsl:variable name="leiudNarvi" select="urn:entryRelationship/urn:observation[urn:code/@code='363820009']"/>
					<xsl:variable name="leiudLuuLiigesLihas" select="urn:entryRelationship/urn:observation[urn:code/@code='364561008']"/>
					<xsl:variable name="leiudRind" select="urn:entryRelationship/urn:observation[urn:code/@code='364370007']"/>
					<xsl:variable name="leiudKuseJaSugu" select="urn:entryRelationship/urn:observation[urn:code/@code='364178005']"/>
					<xsl:variable name="leiudPsyh" select="urn:entryRelationship/urn:observation[urn:code/@code='363870007']"/>
					<xsl:variable name="readKokku" select="count($leiudYld) + count($leiudNahk) + count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + 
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
								<xsl:variable name="nonexistent" select="1"/>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
							<xsl:if test="position() = 1 and (count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidSyda">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudSydaJaVeresoon"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<!-- 
				<xsl:for-each select="$leiudHinga">
					<tr>
						<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + 
							count($leiudSilm) + count($leiudSydaJaVeresoon)) = 0">
							<td><xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute><xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/></xsl:call-template></td>
						</xsl:if>		
						<td><xsl:if test="urn:interpretationCode/@code='FINDING'"><xsl:attribute name="class">red-left-border</xsl:attribute></xsl:if><xsl:value-of select="urn:code/@displayName"/></td>
						<td><xsl:value-of select="urn:text"/></td>
						<td class="hide-in-print table-text-center"></td>
					</tr>
				</xsl:for-each>	
 -->
					<xsl:call-template name="ObjektiivneLeidHinga">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudHinga"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidSeede">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudSeede"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidNarvi">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudNarvi"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:call-template name="ObjektiivneLeidLuu">
						<xsl:with-param name="parentpos" select="position()"/>
						<xsl:with-param name="values" select="$leiudLuuLiigesLihas"/>
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
					<xsl:for-each select="$leiudRind">
						<tr>
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + 
							count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
							<xsl:if test="position() = 1 and ( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + 
							count($leiudSilm) + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) + count($leiudRind)) = 0">
								<td>
									<xsl:attribute name="rowspan"><xsl:value-of select="$readKokku"/></xsl:attribute>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="../../urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
							</xsl:if>
							<td>
								<xsl:if test="urn:interpretationCode/@code='FINDING'">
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
						<xsl:with-param name="parentcounts" select="( count($leiudYld) + count($leiudNahk)+ count($leiudLimaskestad) + count($leiudLymf) + count($leiudKorvNinaNeel) + count($leiudKilpnaare) + count($leiudSilm)  + count($leiudSydaJaVeresoon) + count($leiudHinga) + count($leiudSeede) + count($leiudNarvi) + count($leiudLuuLiigesLihas) + count($leiudRind) + count($leiudKuseJaSugu))"/>
						<xsl:with-param name="kuup" select="urn:effectiveTime/@value"/>
						<xsl:with-param name="readKokku" select="$readKokku"/>
					</xsl:call-template>
				</xsl:for-each>
			</table>
			<!-- section Antropomeetrilised näitajad -->
			<xsl:if test="count($leiud/urn:entry/urn:observation[urn:code/@code='363809009'])+count($leiud/urn:entry/urn:observation[urn:code/@code='50373000'])
			+count($leiud/urn:entry/urn:observation[urn:code/@code='60621009'])+count($leiud/urn:entry/urn:observation[urn:code/@code='276361009'])+count($leiud/urn:entry/urn:observation[urn:code/@code='263495000'])+count($leiud/urn:entry/urn:observation[urn:code/@code='424144002'])+count($leiud/urn:entry/urn:observation[urn:code/@code='420236003'])>0">
				<table class="white-table no-bottom-margin">
					<thead>
						<tr class="sub-header">
							<td colspan="4">
							Antropomeetrilised näitajad
						</td>
						</tr>
						<tr>
							<th>Kuupäev</th>
							<th>Antropomeetrilised näitajad</th>
							<th>Tulem</th>
							<th>Kirjeldus</th>
						</tr>
					</thead>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='363809009']">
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
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='50373000']">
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
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='60621009']">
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
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='276361009']">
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
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='263495000']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Sugu</td>
							<td>
								<xsl:value-of select="urn:value/@displayName"/>
							</td>
							<td>
								<xsl:if test="urn:code/urn:qualifier">Vanusegrupp <xsl:value-of select="urn:code/urn:qualifier/urn:value/@displayName"/>
									<br/>
								</xsl:if>
								<xsl:value-of select="urn:text"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='424144002']">
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>Vanus</td>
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
					<xsl:for-each select="$leiud/urn:entry/urn:observation[urn:code/@code='420236003']">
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
			<xsl:variable name="funktshind" select="$leiud/urn:entry/urn:observation[urn:code/@code='364644000']"/>
			<table class="white-table">
				<xsl:for-each select="$funktshind">
					<xsl:if test="position()=1">
						<thead>
							<tr class="sub-header">
								<td colspan="4">
								Funktsioonide hindamine
							</td>
							</tr>
							<tr>
								<th>Kuupäev</th>
								<th>Funktsioonide hindamine</th>
								<th>Hinnangu kirjeldus</th>
								<th>Abivahend(-id)</th>
							</tr>
						</thead>
					</xsl:if>
					<xsl:variable name="countFUNCVIS" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCVIS'])"/>
					<xsl:variable name="countFUNCHEAR" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCHEAR'])"/>
					<xsl:variable name="countFUNCSPEE" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCSPEE'])"/>
					<xsl:variable name="countFUNCMOTO" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOTO'])"/>
					<xsl:variable name="countFUNCMOV" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOV'])"/>
					<xsl:variable name="countFUNCRESP" select="count(urn:entryRelationship/urn:observation[urn:code/@code='FUNCRESP'])"/>
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCVIS']">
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
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCHEAR']">
						<tr>
							<xsl:if test="$countFUNCVIS=0">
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
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCSPEE']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR=0">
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
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOTO']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE=0">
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
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCMOV']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO=0">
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
					<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='FUNCRESP']">
						<tr>
							<xsl:if test="$countFUNCVIS+$countFUNCHEAR+$countFUNCSPEE+$countFUNCMOTO+$countFUNCRESP=0">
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
										<xsl:value-of select="urn:code/@code"/> - <xsl:value-of select="urn:code/@displayName"/>
										<br/>
									</xsl:if>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:for-each>
				</xsl:for-each>
			</table>
		</div>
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
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}silm{position()}" class="finding-openable obj-finding">
						<xsl:for-each select="urn:entryRelationship">
							<xsl:value-of select="urn:observation/urn:code/@displayName"/>: <xsl:value-of select="urn:observation/urn:value/@value"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}silm{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}silm{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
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
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}syda{position()}" class="finding-openable obj-finding">
						<!-- vererõhk -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='392570002']">
							<xsl:value-of select="urn:code/@displayName"/>
							<br/>
							<xsl:for-each select="urn:entryRelationship/urn:observation">
								<xsl:value-of select="urn:code/@displayName"/>, <xsl:value-of select="urn:targetSiteCode/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
								<xsl:text> </xsl:text>
								<xsl:value-of select="urn:value/@unit"/>
								<br/>
							</xsl:for-each>
						</xsl:for-each>
						<!-- pulss -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='364075005']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:value/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:value/@unit"/>
							<br/>
						</xsl:for-each>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}syda{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}syda{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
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
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}hinga{position()}" class="finding-openable obj-finding">
						<!-- norskamine -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='SNOR']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!-- sage väsimus -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='TIRED']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!--hingamisseisakud-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='BRHALTS']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<!--visuaalne mandibulaarne retrognaatia-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='VMR']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:call-template name="negationIndMap"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}hinga{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}hinga{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}hinga{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- negationIndMap : TAA 25.05.2016 -->
	<xsl:template name="negationIndMap">
		<xsl:choose>
			<xsl:when test="@negationInd='true'">
				<xsl:text>Ei</xsl:text>
			</xsl:when>
			<xsl:when test="@negationInd='false'">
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
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}seede{position()}" class="finding-openable obj-finding">
						<!-- suu limaskest/suuõõs -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='ORCAV_MUC']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<!-- hambad -->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='TEETH']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<!--kõhu palpatsiooni leid-->
						<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='ABDPALP']">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}seede{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}seede{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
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
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}narv{position()}" class="finding-openable obj-finding">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}narv{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}narv{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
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
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}luu{position()}" class="finding-openable obj-finding">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}luu{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}luu{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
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
				<td>
					<xsl:if test="urn:interpretationCode/@code='FINDING'">
						<xsl:attribute name="class">red-left-border</xsl:attribute>
					</xsl:if>
					<xsl:value-of select="urn:code/@displayName"/>
				</td>
				<td>
					<p id="cell-leid-{$parentpos}psyh{position()}" class="finding-openable obj-finding ">
						<xsl:for-each select="urn:entryRelationship/urn:observation">
							<xsl:value-of select="urn:code/@displayName"/>: <xsl:value-of select="urn:text"/>
							<br/>
						</xsl:for-each>
						<br/>
						<xsl:value-of select="urn:text"/>
						<span id="cell-cover-{$parentpos}psyh{position()}" class="table-cell-cover"> </span>
					</p>
				</td>
				<td class="hide-in-print table-text-center">
					<input id="check-leid-{$parentpos}psyh{position()}" type="checkbox" class="leid-checkbox opening-checkbox"/>
					<label for="check-leid-{$parentpos}psyh{position()}" class="nonselectable"/>
				</td>
			</tr>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="UuringudJaProtseduurid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
			<xsl:variable name="translation" select="urn:entry/urn:procedure/urn:code/urn:translation"/>
			<div id="procedures-block" class="data-block">
				<hr/>
				<a id="part-uuringud" class="bookmarklink"/>
				<h2>Uuringud ja protseduurid</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Uuring / protseduur</th>
							<xsl:if test="$translation">
								<th class="show-cell-in-print">Alternatiivkood</th>
							</xsl:if>
							<th>Tulemus</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="uuring" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="info-row">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:for-each select="urn:code">
									<span class="show-text-in-print">
										<xsl:value-of select="@code"/>
										<xsl:text> - </xsl:text>
									</span>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<xsl:if test="$translation">
								<td class="show-cell-in-print">
									<xsl:for-each select="urn:code/urn:translation">
										<xsl:value-of select="@code"/>
										<xsl:text> - </xsl:text>
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
							</xsl:if>
							<td>
								<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']/urn:value">
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<td class="hide-in-print table-text-center">
								<input id="check-uuring-{position()}" type="checkbox" class="uuring-checkbox regular-checkbox opening-checkbox"/>
								<label for="check-uuring-{position()}" class="nonselectable"/>
							</td>
						</tr>
						<tr class="tr-open">
							<td colspan="5">
								<div id="div-uuring-{position()}" class="show-in-print uuring-openable openable">
									<p class="description-text">
										<xsl:value-of select="urn:text"/>
									</p>
									<br/>
									<xsl:for-each select="urn:performer/urn:assignedEntity">
										<xsl:for-each select="urn:assignedPerson/urn:name">
											<p>
												<b>Teostaja: </b>
												<span>
													<xsl:call-template name="Nimi">
														<xsl:with-param name="nimi" select="."/>
													</xsl:call-template>
													<xsl:for-each select="../../urn:id[@root='1.3.6.1.4.1.28284.6.2.4.9']">
														<xsl:text> (</xsl:text>
														<xsl:value-of select="@extension"/>
														<xsl:text>)</xsl:text>
													</xsl:for-each>
												</span>
											</p>
										</xsl:for-each>
										<xsl:for-each select="ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
											<p>
												<b>Eriala: </b>
												<span>
													<xsl:value-of select="@extension"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@assigningAuthorityName"/>
												</span>
											</p>
										</xsl:for-each>
									</xsl:for-each>
								</div>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Operatsioonid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
			<div id="operations-block" class="data-block">
				<a id="part-operatsioonid" class="bookmarklink"/>
				<hr/>
				<h2>Operatsioonid</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Operatsiooni nimetus NCSP</th>
							<th>Alternatiivkood</th>
							<th>Anesteesia liik</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="operatsioon" status_text="Vaata lisavahendeid ja kirjeldusi;Peida lisavahendid ja kirjeldused">Vaata lisavahendeid ja kirjeldusi</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry/urn:procedure">
						<tr class="info-row">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<p>
									<xsl:value-of select="urn:code/@displayName"/>
								</p>
								<xsl:for-each select="urn:code/urn:qualifier/urn:value">
									<p>
										<xsl:value-of select="@displayName"/>
									</p>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:code/urn:translation">
									<xsl:value-of select="@code"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="@displayName"/>
								</xsl:for-each>
							</td>
							<td>
								<xsl:value-of select="urn:methodCode/@displayName"/>
							</td>
							<td class="hide-in-print table-text-center">
								<input id="check-operatsioon-{position()}" type="checkbox" class="operatsioon-checkbox regular-checkbox opening-checkbox"/>
								<label for="check-operatsioon-{position()}" class="nonselectable"/>
							</td>
						</tr>
						<tr class="tr-open">
							<td colspan="5">
								<div id="div-operatsioon-{position()}" class="show-in-print operatsioon-openable openable">
									<xsl:for-each select="urn:entryRelationship/urn:supply/urn:code">
										<p class="description-text">
											<xsl:value-of select="@displayName"/>
										</p>
									</xsl:for-each>
									<xsl:for-each select="urn:text">
										<p class="wordwrap description-text">
											<xsl:value-of select="."/>
										</p>
									</xsl:for-each>
									<xsl:for-each select="urn:performer/urn:assignedEntity">
										<xsl:for-each select="urn:assignedPerson/urn:name">
											<p>
												<b>Teostaja: </b>
												<span>
													<xsl:call-template name="Nimi">
														<xsl:with-param name="nimi" select="."/>
													</xsl:call-template>
													<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
														<xsl:text> (</xsl:text>
														<xsl:value-of select="@extension"/>
														<xsl:text>)</xsl:text>
													</xsl:for-each>
												</span>
											</p>
										</xsl:for-each>
										<xsl:for-each select="ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
											<p>
												<b>Eriala: </b>
												<span>
													<xsl:value-of select="@extension"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@assigningAuthorityName"/>
												</span>
											</p>
										</xsl:for-each>
									</xsl:for-each>
								</div>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Koloskoopia">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='KOLO']">
			<div id="colposcopia-block" class="data-block">
				<a id="part-koloskoopiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Koloskoopia uuringud</h2>
				<xsl:for-each select="urn:entry">
					<xsl:variable name="proc_position" select="position()"/>
					<table class="white-table">
						<thead>
							<tr>
								<th>Uuringu kuupäev</th>
								<th>Uuring EHK järgi</th>
								<xsl:choose>
									<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '416237000'">
										<th>Uuringu ärajäämise või katkestamise põhjus</th>
									</xsl:when>
									<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '394908001'">
										<th>Uuringu ärajäämise või katkestamise põhjus</th>
									</xsl:when>
									<xsl:otherwise>
										<th>Soole ettevalmistuse kvaliteet</th>
										<th>Umbsoolde jõudmine</th>
										<th>Koloskoobi väljatoomise aeg minutites</th>
									</xsl:otherwise>
								</xsl:choose>
							</tr>
						</thead>
						<tr>
							<td>
								<xsl:for-each select="urn:procedure/urn:effectiveTime">
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</xsl:for-each>
							</td>
							<td>
								<xsl:value-of select="urn:procedure/urn:code/@code"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="urn:procedure/urn:code/@displayName"/>
							</td>
							<xsl:choose>
								<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '416237000'">
									<td>
										<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:value/@displayName"/>
									</td>
								</xsl:when>
								<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '394908001'">
									<td>
										<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:value/@displayName"/>
									</td>
								</xsl:when>
								<xsl:otherwise>
									<td>
										<xsl:if test="urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code = 'PROC_QUAL_INDIC']">
											<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '473205007']/urn:observation/urn:value/@displayName"/>
										</xsl:if>
									</td>
									<td>
										<xsl:if test="urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code = 'PROC_QUAL_INDIC']">
											<xsl:choose>
												<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = 'REACH_CECUM']/urn:observation/@negationInd= 'true'">
													<xsl:text>ei</xsl:text>
												</xsl:when>
												<xsl:otherwise>
													<xsl:text>jah</xsl:text>
												</xsl:otherwise>
											</xsl:choose>
										</xsl:if>
									</td>
									<td>
										<xsl:if test="urn:procedure/urn:entryRelationship/urn:observation[urn:code/@code = 'PROC_QUAL_INDIC']">
											<xsl:value-of select="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = 'REM_OF_COLO']/urn:observation/urn:value/@value"/>
										</xsl:if>
									</td>
								</xsl:otherwise>
							</xsl:choose>
						</tr>
					</table>
					<xsl:choose>
						<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '416237000'">
						</xsl:when>
						<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code = '394908001'">
						</xsl:when>
						<xsl:otherwise>
							<table class="white-table table-with-list-link">
								<thead>
									<tr>
										<th>Uuringu leid</th>
										<xsl:variable name="totalPlacement_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode)"/>
										<xsl:if test="$totalPlacement_1 != 0">
											<th>Leiu paige</th>
										</xsl:if>
										<xsl:variable name="totalDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode/urn:originalText)"/>
										<xsl:if test="$totalDescription_1 != 0">
											<th>Leiu paikme kirjeldus</th>
										</xsl:if>
										<xsl:variable name="totalSize_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008'])"/>
										<xsl:if test="$totalSize_1 != 0">
											<th>Polüübi suurus mm</th>
										</xsl:if>
										<xsl:variable name="totalShapeDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002'])"/>
										<xsl:if test="$totalShapeDescription_1 != 0">
											<th>Polüübi kuju kirjeldus</th>
										</xsl:if>
										<xsl:variable name="totalEndoDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '41329004'])"/>
										<xsl:if test="$totalEndoDescription_1 != 0">
											<th>Polüübi koe endoskoopiline kirjeldus</th>
										</xsl:if>
										<xsl:variable name="totalRemoval_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006'])"/>
										<xsl:if test="$totalRemoval_1 != 0">
											<th>Polüübi eemaldamise täielikkus</th>
										</xsl:if>
										<xsl:variable name="totalHisto" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:act)"/>
										<xsl:if test="$totalHisto != 0">
											<th>Histoloogia tellimus</th>
										</xsl:if>
										<xsl:variable name="totalExactDescription_1" select="count(urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:text)"/>
										<xsl:if test="$totalExactDescription_1 != 0">
											<th class="hide-in-print table-text-center w-12">
												<a class="list-link toggle-link" block_name="koloskoopiauuring{$proc_position}" status_text="Vaata täpsustust;Peida täpsustus">Vaata täpsustust</a>
											</th>
										</xsl:if>
									</tr>
								</thead>
								<xsl:for-each select="urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']">
									<xsl:variable name="position" select="position()"/>
									<xsl:variable name="koloRows">
										<xsl:call-template name="KoloRowSpan">
											<xsl:with-param name="number" select="count(urn:observation/urn:entryRelationship[@typeCode = 'COMP'])"/>
										</xsl:call-template>
									</xsl:variable>
									<tr class="info-row">
										<td rowspan="{$koloRows}">
											<b>
												<xsl:value-of select="urn:observation/urn:value/@displayName"/>
											</b>
										</td>
										<xsl:variable name="totalPlacement_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode)"/>
										<xsl:if test="$totalPlacement_2 != 0">
											<td rowspan="{$koloRows}">
												<xsl:value-of select="urn:observation/urn:targetSiteCode/@displayName"/>
											</td>
										</xsl:if>
										<xsl:variable name="totalDescription_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:targetSiteCode/urn:originalText)"/>
										<xsl:if test="$totalDescription_2 != 0">
											<td rowspan="{$koloRows}">
												<xsl:value-of select="urn:observation/urn:targetSiteCode/urn:originalText"/>
											</td>
										</xsl:if>
										<xsl:choose>
											<xsl:when test="urn:observation/urn:entryRelationship[@typeCode = 'COMP']">
												<xsl:for-each select="urn:observation/urn:entryRelationship[@typeCode = 'COMP']">
													<xsl:if test="position() = 1">
														<xsl:variable name="totalSize_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008'])"/>
														<xsl:if test="$totalSize_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008']">
																	<td>
																		<xsl:value-of select="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008']/urn:observation/urn:value/@value"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
														<xsl:variable name="totalShapeDescription_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002'])"/>
														<xsl:if test="$totalShapeDescription_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002']">
																	<td>
																		<xsl:value-of select="urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002']/urn:observation/urn:value/@displayName"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
														<xsl:variable name="totalEndoDescription_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '41329004'])"/>
														<xsl:if test="$totalEndoDescription_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:code/@code = '41329004'">
																	<td>
																		<xsl:value-of select="urn:observation/urn:value/@displayName"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
														<xsl:variable name="totalRemoval_2" select="count(../../../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006'])"/>
														<xsl:if test="$totalRemoval_2 != 0">
															<xsl:choose>
																<xsl:when test="urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006']">
																	<td>
																		<xsl:value-of select="urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006']/urn:procedure/urn:methodCode/@displayName"/>
																	</td>
																</xsl:when>
																<xsl:otherwise>
																	<td/>
																</xsl:otherwise>
															</xsl:choose>
														</xsl:if>
													</xsl:if>
												</xsl:for-each>
											</xsl:when>
											<xsl:otherwise>
												<xsl:variable name="totalSize_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '372258008'])"/>
												<xsl:if test="$totalSize_3 != 0">
													<td/>
												</xsl:if>
												<xsl:variable name="totalShapeDescription_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '300842002'])"/>
												<xsl:if test="$totalShapeDescription_3 != 0">
													<td/>
												</xsl:if>
												<xsl:variable name="totalEndoDescription_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship[urn:observation/urn:code/@code = '41329004'])"/>
												<xsl:if test="$totalEndoDescription_3 != 0">
													<td/>
												</xsl:if>
												<xsl:variable name="totalRemoval_3" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:observation/urn:entryRelationship[urn:procedure/urn:code/@code = '82035006'])"/>
												<xsl:if test="$totalRemoval_3 != 0">
													<td/>
												</xsl:if>
											</xsl:otherwise>
										</xsl:choose>
										<xsl:variable name="totalHisto_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:entryRelationship/urn:act)"/>
										<xsl:if test="$totalHisto_2 != 0">
											<td rowspan="{$koloRows}">
												<xsl:if test="urn:observation/urn:entryRelationship/urn:act">
													<xsl:choose>
														<xsl:when test="urn:observation/urn:entryRelationship/urn:act/@negationInd = 'true'">
															<xsl:text>ei</xsl:text>
														</xsl:when>
														<xsl:otherwise>
															<xsl:text>jah</xsl:text>
														</xsl:otherwise>
													</xsl:choose>
												</xsl:if>
											</td>
										</xsl:if>
										<xsl:variable name="totalExactDescription_2" select="count(../../urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = 'PROC']/urn:observation/urn:text)"/>
										<xsl:if test="$totalExactDescription_2 != 0">
											<td rowspan="{$koloRows}" class="hide-in-print table-text-center">
												<xsl:if test="urn:observation/urn:text">
													<input id="check-koloskoopiauuring-{$position}{$proc_position}" type="checkbox" class="koloskoopiauuring{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
													<label for="check-koloskoopiauuring-{$position}{$proc_position}" class="nonselectable"/>
												</xsl:if>
											</td>
										</xsl:if>
									</tr>
									<xsl:for-each select="urn:observation/urn:entryRelationship[@typeCode = 'COMP']">
										<xsl:if test="position() > 1">
											<tr>
												<td>
													<xsl:value-of select="urn:observation/urn:entryRelationship[2]/urn:observation/urn:value/@value"/>
												</td>
												<td>
													<xsl:value-of select="urn:observation/urn:entryRelationship[1]/urn:observation/urn:value/@displayName"/>
												</td>
												<td>
													<xsl:value-of select="urn:observation/urn:value/@displayName"/>
												</td>
												<td>
													<xsl:value-of select="urn:observation/urn:entryRelationship[3]/urn:procedure/urn:methodCode/@displayName"/>
												</td>
											</tr>
										</xsl:if>
									</xsl:for-each>
									<xsl:for-each select="urn:observation/urn:text">
										<tr class="tr-open">
											<td colspan="9">
												<div id="div-koloskoopiauuring-{$position}{$proc_position}" class="show-in-print koloskoopiauuring{$proc_position}-openable openable">
													<b>
														<xsl:text>Uuringu leiu täpsustus: </xsl:text>
													</b>
													<xsl:value-of select="."/>
												</div>
											</td>
										</tr>
									</xsl:for-each>
								</xsl:for-each>
							</table>
							<xsl:for-each select="urn:procedure/urn:entryRelationship[urn:observation/urn:code/@code = '116224001']">
								<table class="white-table">
									<tr class="info-row">
										<th>
											Uuringu tüsistused
										</th>
										<xsl:if test="urn:observation/urn:text">
											<th class="hide-in-print table-text-center w-12">
												<a class="list-link toggle-link" block_name="koloskoopiauuringtysistused{$proc_position}" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
											</th>
										</xsl:if>
									</tr>
									<xsl:variable name="Tysistused" select="count(urn:observation/urn:value)"/>
									<xsl:for-each select="urn:observation/urn:value">
										<tr class="info-row">
											<td>
												<xsl:value-of select="@displayName"/>
											</td>
											<xsl:if test="position() = 1">
												<xsl:if test="../urn:text">
													<td rowspan="{$Tysistused}" class="hide-in-print table-text-center">
														<input id="check-koloskoopiauuringtysistused-{$proc_position}" type="checkbox" class="koloskoopiauuringtysistused{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
														<label for="check-koloskoopiauuringtysistused-{$proc_position}" class="nonselectable"/>
													</td>
												</xsl:if>
											</xsl:if>
										</tr>
									</xsl:for-each>
									<xsl:if test="urn:observation/urn:text">
										<tr class="tr-open">
											<td colspan="2">
												<div id="div-koloskoopiauuringtysistused-{$proc_position}" class="show-in-print koloskoopiauuringtysistused{$proc_position}-openable openable">
													<b>
														<xsl:text>Uuringu tüsistuste kirjeldus: </xsl:text>
													</b>
													<xsl:value-of select="urn:observation/urn:text"/>
												</div>
											</td>
										</tr>
									</xsl:if>
								</table>
							</xsl:for-each>
							<xsl:for-each select="urn:procedure/urn:code">
								<table class="white-table">
									<xsl:variable name="Ravimenetlused" select="count(urn:qualifier)"/>
									<tr class="info-row">
										<th>
											Ravimenetlused, seotud teenused<br/>
											Uuring EHK järgi
										</th>
										<xsl:if test="urn:originalText">
											<th class="hide-in-print table-text-center w-12">
												<a class="list-link toggle-link" block_name="koloskoopiauuringravimenetlus{$proc_position}" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
											</th>
										</xsl:if>
									</tr>
									<xsl:if test="$Ravimenetlused = 0">
										<tr class="info-row">
											<td>
												-
											</td>
											<xsl:if test="urn:originalText">
												<td class="hide-in-print table-text-center">
													<input id="check-koloskoopiauuringravimenetlus-{$proc_position}" type="checkbox" class="koloskoopiauuringravimenetlus{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
													<label for="check-koloskoopiauuringravimenetlus-{$proc_position}" class="nonselectable"/>
												</td>
											</xsl:if>
										</tr>
									</xsl:if>
									<xsl:for-each select="urn:qualifier">
										<xsl:choose>
											<xsl:when test="position() = 1">
												<tr class="info-row">
													<td>
														<xsl:value-of select="urn:value/@code"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:value/@displayName"/>
													</td>
													<xsl:if test="../urn:originalText">
														<td rowspan="{$Ravimenetlused}" class="hide-in-print table-text-center">
															<input id="check-koloskoopiauuringravimenetlus-{$proc_position}" type="checkbox" class="koloskoopiauuringravimenetlus{$proc_position}-checkbox regular-checkbox opening-checkbox"/>
															<label for="check-koloskoopiauuringravimenetlus-{$proc_position}" class="nonselectable"/>
														</td>
													</xsl:if>
												</tr>
											</xsl:when>
											<xsl:otherwise>
												<tr class="info-row">
													<td>
														<xsl:value-of select="urn:value/@code"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:value/@displayName"/>
													</td>
												</tr>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:for-each>
									<xsl:if test="urn:originalText">
										<tr class="tr-open">
											<td colspan="2">
												<div id="div-koloskoopiauuringravimenetlus-{$proc_position}" class="show-in-print koloskoopiauuringravimenetlus{$proc_position}-openable openable">
													<b>
														<xsl:text>Ravimenetluse kirjeldus: </xsl:text>
													</b>
													<xsl:value-of select="."/>
												</div>
											</td>
										</tr>
									</xsl:if>
								</table>
							</xsl:for-each>
							<xsl:for-each select="urn:procedure/urn:performer">
								<table class="white-table">
									<tr class="tr-open">
										<td colspan="2">
											<div class="openable show-block">
												<p>
													<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
														<b>Teostaja: </b>
														<span>
															<xsl:call-template name="Nimi">
																<xsl:with-param name="nimi" select="."/>
															</xsl:call-template>
															<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
													</xsl:for-each>
													<br/>
													<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
														<b>Eriala: </b>
														<span>
															<xsl:value-of select="@extension"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="@assigningAuthorityName"/>
														</span>
													</xsl:for-each>
													<br/>
													<xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
														<b>Tervishoiuasutus: </b>
														<span>
															<xsl:value-of select="."/>
															<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
													</xsl:for-each>
												</p>
											</div>
										</td>
									</tr>
								</table>
							</xsl:for-each>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:for-each>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="KoloRowSpan">
		<xsl:param name="number"/>
		<xsl:choose>
			<xsl:when test="$number = 0">
				<xsl:value-of select="1"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$number"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="RadioloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
			<div id="radiology-block" class="data-block">
				<a id="part-radioloogiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Radioloogilised uuringud</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Kuupäev</th>
							<th>Uuring EHK järgi</th>
							<th class="show-cell-in-print">Radioloogiline uuring</th>
							<xsl:if test="number($documentVersion) >= 8">
								<th>Uuringu liik</th>
							</xsl:if>
							<xsl:choose>
								<xsl:when test="number($documentVersion) >= 8">
									<th>Kehapiirkond</th>
								</xsl:when>
								<xsl:otherwise>
									<th>Uuringu paige</th>
								</xsl:otherwise>
							</xsl:choose>
							<th>Tulemus</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="radioloogiaulesvote" status_text="Vaata ülesvõtte andmeid;Peida ülesvõtte andmed">Vaata ülesvõtte andmeid</a>
							</th>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="radioloogiauuring" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry">
						<xsl:variable name="index" select="position()"/>
						<xsl:for-each select="urn:observation">
							<tr class="info-row">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td class="ehk-table-container">
									<table class="radiology-ehk-table">
										<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]">
											<tr>
												<td>
													<xsl:value-of select="@code"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@displayName"/>
													<xsl:if test="count(urn:qualifier/urn:value[@code=../../@code])>0">
														<xsl:text> ( x </xsl:text>
														<xsl:value-of select="count(urn:qualifier/urn:value[@code=../../@code]) + count(@code)"/>
														<xsl:text> ) </xsl:text>
													</xsl:if>
												</td>
											</tr>
										</xsl:for-each>
										<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]/urn:qualifier[not(urn:value/@code = preceding-sibling::urn:qualifier/urn:value/@code)]">
											<xsl:variable name="qualifierCode" select="urn:value/@code"/>
											<xsl:if test="urn:value[@code !=../../@code]">
												<tr>
													<td>
														<xsl:value-of select="urn:value/@code"/>
														<xsl:text> - </xsl:text>
														<xsl:value-of select="urn:value/@displayName"/>
														<xsl:if test="count(../urn:qualifier/urn:value[@code = $qualifierCode])>1">
															<xsl:text> ( x </xsl:text>
															<xsl:value-of select="count(../urn:qualifier/urn:value[@code = $qualifierCode])"/>
															<xsl:text> ) </xsl:text>
														</xsl:if>
													</td>
												</tr>
											</xsl:if>
										</xsl:for-each>
									</table>
								</td>
								<td class="show-cell-in-print">
									<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]/urn:translation">
										<span class="show-text-in-print">
											<xsl:value-of select="@code"/>
											<xsl:text> - </xsl:text>
										</span>
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<xsl:if test="number($documentVersion) >= 8">
									<td>
										<xsl:for-each select="urn:methodCode">
											<xsl:value-of select="@displayName"/>
										</xsl:for-each>
									</td>
								</xsl:if>
								<td>
									<xsl:for-each select="urn:targetSiteCode">
										<xsl:choose>
											<xsl:when test="count(urn:qualifier) >= 1">
												<xsl:value-of select="@displayName"/>
												<xsl:text> - </xsl:text>
												<xsl:for-each select="urn:qualifier">
													<xsl:value-of select="urn:value/@displayName"/>
													<xsl:if test="position() != last()">
														<xsl:text>, </xsl:text>
													</xsl:if>
												</xsl:for-each>
											</xsl:when>
											<xsl:otherwise>
												<xsl:value-of select="@displayName"/>
											</xsl:otherwise>
										</xsl:choose>
										<xsl:if test="position() != last()">
											<xsl:text>, </xsl:text>
										</xsl:if>
									</xsl:for-each>
								</td>
								<td>
									<xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-radioloogiaulesvote-{$index}" type="checkbox" class="radioloogiaulesvote-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-radioloogiaulesvote-{$index}" class="nonselectable"/>
								</td>
								<td class="hide-in-print table-text-center">
									<input id="check-radioloogiauuring-{$index}" type="checkbox" class="radioloogiauuring-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-radioloogiauuring-{$index}" class="nonselectable"/>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="8">
									<div id="div-radioloogiauuring-{$index}" class="show-in-print radioloogiauuring-openable openable">
										<xsl:for-each select="urn:entryRelationship[urn:observation/urn:code/@code='PROC']">
											<xsl:for-each select="urn:observation">
												<xsl:for-each select="urn:text">
													<p class="description-text">
														<xsl:value-of select="."/>
													</p>
												</xsl:for-each>
												<xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
													<p>
														<b>Tulemus: </b>
														<xsl:value-of select="@displayName"/>
														<br/>
													</p>
												</xsl:for-each>
												<xsl:for-each select="urn:performer">
													<p>
														<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
															<b>Hindaja: </b>
															<span>
																<xsl:call-template name="Nimi">
																	<xsl:with-param name="nimi" select="."/>
																</xsl:call-template>
																<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
																	<xsl:text> (</xsl:text>
																	<xsl:value-of select="@extension"/>
																	<xsl:text>)</xsl:text>
																</xsl:for-each>
															</span>
															<br/>
														</xsl:for-each>
														<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
															<b>Eriala: </b>
															<span>
																<xsl:value-of select="@extension"/>
																<xsl:text> - </xsl:text>
																<xsl:value-of select="@assigningAuthorityName"/>
															</span>
															<br/>
														</xsl:for-each>
														<xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
															<b>Tervishoiuasutus: </b>
															<span>
																<xsl:value-of select="."/>
																<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
																	<xsl:text> (</xsl:text>
																	<xsl:value-of select="@extension"/>
																	<xsl:text>)</xsl:text>
																</xsl:for-each>
															</span>
															<br/>
														</xsl:for-each>
														<xsl:for-each select="urn:time">
															<b>Hindamise aeg: </b>
															<span>
																<xsl:call-template name="Kuupäev">
																	<xsl:with-param name="kuupäev" select="@value"/>
																</xsl:call-template>
															</span>
															<br/>
														</xsl:for-each>
													</p>
												</xsl:for-each>
											</xsl:for-each>
										</xsl:for-each>
									</div>
								</td>
							</tr>
							<tr class="tr-open">
								<td colspan="8">
									<div id="div-radioloogiaulesvote-{$index}" class="show-in-print radioloogiaulesvote-openable openable">
										<p>
											<xsl:for-each select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.90']">
												<b>Accession number: </b>
												<xsl:value-of select="@extension"/>
												<br/>
											</xsl:for-each>
											<xsl:for-each select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.38']">
												<b>SUID: </b>
												<xsl:value-of select="@extension"/>
												<br/>
											</xsl:for-each>
										</p>
										<p>
											<xsl:choose>
												<xsl:when test="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:text">
													<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:text">
														<b>Kiirgusdoos: </b>
														<xsl:value-of select="text()"/>
														<br/>
													</xsl:for-each>
												</xsl:when>
												<xsl:otherwise>
													<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:value">
														<b>Kiirgusdoos: </b>
														<xsl:value-of select="@value"/>
														<xsl:text> </xsl:text>
														<xsl:value-of select="@unit"/>
														<br/>
													</xsl:for-each>
												</xsl:otherwise>
											</xsl:choose>
											<xsl:for-each select="urn:author/urn:assignedAuthor/urn:id[@root='1.3.6.1.4.1.3516.13.3.1.1.2.7.17']">
												<b>Seadme number: </b>
												<xsl:value-of select="@extension"/>
												<br/>
											</xsl:for-each>
											<xsl:for-each select="urn:author/urn:assignedAuthor/urn:assignedAuthoringDevice/urn:manufacturerModelName">
												<b>Seadme tüüp: </b>
												<xsl:value-of select="."/>
												<br/>
											</xsl:for-each>
										</p>
										<xsl:for-each select="urn:performer/urn:assignedEntity">
											<p>
												<xsl:for-each select="urn:assignedPerson/urn:name">
													<b>Teostaja: </b>
													<span>
														<xsl:call-template name="Nimi">
															<xsl:with-param name="nimi" select="."/>
														</xsl:call-template>
														<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
															<xsl:text> (</xsl:text>
															<xsl:value-of select="@extension"/>
															<xsl:text>)</xsl:text>
														</xsl:for-each>
													</span>
													<br/>
												</xsl:for-each>
												<xsl:for-each select="urn:representedOrganization/urn:name">
													<b>Tervishoiuasutus: </b>
													<span>
														<xsl:value-of select="."/>
														<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
															<xsl:text> (</xsl:text>
															<xsl:value-of select="@extension"/>
															<xsl:text>)</xsl:text>
														</xsl:for-each>
													</span>
												</xsl:for-each>
											</p>
										</xsl:for-each>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="PatoloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
			<div id="patology-block" class="data-block">
				<a id="part-patoloogiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Patoloogia uuringud</h2>
				<table class="white-table table-with-list-link">
					<thead>
						<tr>
							<th>Proovivõtmise kuupäev</th>
							<xsl:if test="number($documentVersion) &lt; 8">
								<th>
									Uuring
									<span class="show-text-in-print"> LOINC järgi</span>
								</th>
							</xsl:if>
							<th class="show-cell-in-print">Uuring EHK järgi</th>
							<th>Uuringu paige</th>
							<th>Proovimaterjal</th>
							<th>Proovimaterjali adekvaatsus</th>
							<xsl:if test="number($documentVersion) &lt; 8">
								<th>Tulemus</th>
							</xsl:if>
							<th class="hide-in-print table-text-center w-12">
								<a class="list-link toggle-link" block_name="patoloogiauuring" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
							</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry">
						<xsl:variable name="index" select="position()"/>
						<xsl:variable name="rows">
							<xsl:choose>
								<xsl:when test="count(urn:observation/urn:value) &gt; count(urn:observation/urn:code/urn:translation)">
									<xsl:value-of select="count(urn:observation/urn:value)"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="count(urn:observation/urn:code/urn:translation)"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:variable>
						<xsl:for-each select="urn:observation">
							<tr class="info-row">
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:productOf/ext:process">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="ext:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:for-each>
								</td>
								<xsl:if test="number($documentVersion) &lt; 8">
									<td rowspan="{$rows}">
										<xsl:for-each select="urn:code">
											<span class="show-text-in-print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
											</span>
											<xsl:value-of select="@displayName"/>
										</xsl:for-each>
									</td>
								</xsl:if>
								<xsl:for-each select="urn:code/urn:translation[1]">
									<xsl:choose>
										<xsl:when test="position() = count(../urn:translation)">
											<td rowspan="{$rows}" class="show-cell-in-print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
												<xsl:value-of select="@displayName"/>
											</td>
										</xsl:when>
										<xsl:otherwise>
											<td class="show-cell-in-print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
												<xsl:value-of select="@displayName"/>
											</td>
										</xsl:otherwise>
									</xsl:choose>
								</xsl:for-each>
								<xsl:if test="not(urn:code/urn:translation)">
									<td rowspan="{$rows}" class="show-cell-in-print">
									&#160; 
									</td>
								</xsl:if>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:productOf/ext:process/ext:targetSiteCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen">
										<xsl:value-of select="ext:specimenNatural/ext:code/@displayName"/>
									</xsl:for-each>
								</td>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:subjectOf1/ext:specimenObservationEvent[ext:code/@code='SPECVALUE']/ext:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.271.')]">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<xsl:if test="number($documentVersion) &lt; 8">
									<xsl:for-each select="urn:value[1]">
										<xsl:choose>
											<xsl:when test="position() = count(../urn:value)">
												<td rowspan="{$rows}">
													<xsl:value-of select="@displayName"/>
												</td>
											</xsl:when>
											<xsl:otherwise>
												<td>
													<xsl:value-of select="@displayName"/>
												</td>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:for-each>
								</xsl:if>
								<td rowspan="{$rows}" class="hide-in-print table-text-center">
									<input id="check-patoloogiauuring-{$index}" type="checkbox" class="patoloogiauuring-checkbox regular-checkbox opening-checkbox"/>
									<label for="check-patoloogiauuring-{$index}" class="nonselectable"/>
								</td>
							</tr>
							<xsl:choose>
								<xsl:when test="count(urn:value) &gt; count(urn:code/urn:translation)">
									<xsl:for-each select="urn:value">
										<xsl:variable name="position" select="position()"/>
										<xsl:if test="position() > 1">
											<tr class="info-row">
												<xsl:choose>
													<xsl:when test="position() &lt; count(../urn:code/urn:translation)">
														<td class="show-cell-in-print">
															<xsl:value-of select="../urn:code/urn:translation[$position]/@code"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="../urn:code/urn:translation[$position]/@displayName"/>
														</td>
													</xsl:when>
													<xsl:when test="position() = count(../urn:code/urn:translation)">
														<xsl:variable name="lastCell">
															<xsl:value-of select="$rows - position() + 1"/>
														</xsl:variable>
														<td rowspan="{$lastCell}" class="show-cell-in-print">
															<xsl:value-of select="../urn:code/urn:translation[$position]/@code"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="../urn:code/urn:translation[$position]/@displayName"/>
														</td>
													</xsl:when>
													<xsl:otherwise>
													</xsl:otherwise>
												</xsl:choose>
												<xsl:if test="number($documentVersion) &lt; 8">
													<td>
														<xsl:value-of select="@displayName"/>
													</td>
												</xsl:if>
											</tr>
										</xsl:if>
									</xsl:for-each>
								</xsl:when>
								<xsl:otherwise>
									<xsl:for-each select="urn:code/urn:translation">
										<xsl:variable name="position" select="position()"/>
										<xsl:if test="position() > 1">
											<tr class="info-row">
												<td class="show-cell-in-print">
													<xsl:value-of select="@code"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@displayName"/>
												</td>
												<xsl:if test="number($documentVersion) &lt; 8">
													<xsl:choose>
														<xsl:when test="position() &lt; count(../../urn:value)">
															<td>
																<xsl:value-of select="../../urn:value[$position]/@displayName"/>
															</td>
														</xsl:when>
														<xsl:when test="position() = count(../../urn:value)">
															<xsl:variable name="lastCell">
																<xsl:value-of select="$rows - position() + 1"/>
															</xsl:variable>
															<td rowspan="{$lastCell}">
																<xsl:value-of select="../../urn:value[$position]/@displayName"/>
															</td>
														</xsl:when>
														<xsl:otherwise>
														</xsl:otherwise>
													</xsl:choose>
												</xsl:if>
											</tr>
										</xsl:if>
									</xsl:for-each>
								</xsl:otherwise>
							</xsl:choose>
							<tr class="tr-open">
								<td colspan="8">
									<div id="div-patoloogiauuring-{$index}" class="show-in-print patoloogiauuring-openable openable">
										<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']">
											<xsl:for-each select="urn:text">
												<p class="description-text">
													<xsl:value-of select="."/>
												</p>
											</xsl:for-each>
											<xsl:for-each select="urn:performer">
												<p>
													<xsl:for-each select="urn:assignedEntity/urn:assignedPerson/urn:name">
														<b>Hindaja: </b>
														<span>
															<xsl:call-template name="Nimi">
																<xsl:with-param name="nimi" select="."/>
															</xsl:call-template>
															<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
														<br/>
													</xsl:for-each>
													<xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
														<b>Eriala: </b>
														<span>
															<xsl:value-of select="@extension"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="@assigningAuthorityName"/>
														</span>
														<br/>
													</xsl:for-each>
													<xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
														<b>Tervishoiuasutus: </b>
														<span>
															<xsl:value-of select="."/>
															<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
																<xsl:text> (</xsl:text>
																<xsl:value-of select="@extension"/>
																<xsl:text>)</xsl:text>
															</xsl:for-each>
														</span>
														<br/>
													</xsl:for-each>
													<xsl:for-each select="urn:time">
														<b>Hindamise aeg: </b>
														<span>
															<xsl:call-template name="Kuupäev">
																<xsl:with-param name="kuupäev" select="@value"/>
															</xsl:call-template>
														</span>
														<br/>
													</xsl:for-each>
												</p>
											</xsl:for-each>
										</xsl:for-each>
									</div>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="AnalüüsidVana">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
			<div id="analysis-block" class="data-block">
				<a id="part-analyysid" class="bookmarklink"/>
				<hr/>
				<a id="show-ref-link" class="right hide-in-print top-margin">
					<b status_text="Näita Referentsväärtusi ja ühikuid;Peida referentsväärtused ja ühikud">Näita Referentsväärtusi ja ühikuid</b>
				</a>
				<h2>Analüüsid</h2>
				<fieldset id="set1" style="border: 0px;">
					<!-- vajalik referentsvaartuse hoveriks -->
					<div id="analysis-container">
						<div id="analysis-table-container" class="sample">
							<table id="analysis-table" class="white-table">
								<xsl:variable name="procedures">
									<xsl:for-each select="urn:entry/urn:procedure">
										<xsl:sort select="urn:code/@code"/>
										<xsl:sort select="urn:entryRelationship/urn:observation/urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code"/>
										<xsl:copy-of select="."/>
									</xsl:for-each>
								</xsl:variable>
								<xsl:variable name="allTimeList">
									<xsl:for-each select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:effectiveTime">
										<xsl:sort select="@value"/>
										<xsl:copy-of select="."/>
									</xsl:for-each>
									<!--parandus 13.04.2017-->
									<xsl:for-each select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation/urn:effectiveTime">
										<xsl:sort select="@value"/>
										<xsl:copy-of select="."/>
									</xsl:for-each>
								</xsl:variable>
								<xsl:choose>
									<xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
										<xsl:call-template name="AnalüüsidSisuVana">
											<xsl:with-param name="procedureNodeList" select="msxsl:node-set($procedures)/node()"/>
											<xsl:with-param name="allTimeNodeList" select="msxsl:node-set($allTimeList)/node()"/>
										</xsl:call-template>
									</xsl:when>
									<xsl:otherwise>
										<xsl:call-template name="AnalüüsidSisuVana">
											<xsl:with-param name="procedureNodeList" select="exsl:node-set($procedures)/node()"/>
											<xsl:with-param name="allTimeNodeList" select="exsl:node-set($allTimeList)/node()"/>
										</xsl:call-template>
									</xsl:otherwise>
								</xsl:choose>
							</table>
							<!-- table_analysis_values lõpp -->
						</div>
						<!-- div_analysis_values -->
					</div>
				</fieldset>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="AnalüüsidSisuVana">
		<xsl:param name="procedureNodeList"/>
		<xsl:param name="allTimeNodeList"/>
		<!-- checkboxid -->
		<thead>
			<tr>
				<td title="Vali kõik kuupäevad printimiseks">
					<input id="check-analysis-all-col" type="checkbox" class="analysis-checkbox"/>
					<label for="check-analysis-all-col" class="nonselectable"/>
				</td>
				<td/>
				<td/>
				<td/>
				<!-- $allTimeNodeList distinct -->
				<xsl:for-each select="$allTimeNodeList">
					<xsl:variable name="time" select="."/>
					<xsl:variable name="position" select="position() - 1"/>
					<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
						<td title="Printimiseks märgista kast">
							<input id="check-analysis-col-{position()}" type="checkbox" class="analysis-col-checkbox analysis-checkbox"/>
							<label for="check-analysis-col-{position()}" class="nonselectable"/>
						</td>
					</xsl:if>
				</xsl:for-each>
			</tr>
			<!-- header -->
			<tr>
				<th title="Vali kõik analüüsid printimiseks">
					<input id="check-analysis-all-row" type="checkbox" class="analysis-row-checkbox analysis-checkbox"/>
					<label for="check-analysis-all-row" class="nonselectable"/>
				</th>
				<th>Analüüs</th>
				<th>Parameeter</th>
				<th>Referentsväärtus ja ühik</th>
				<xsl:for-each select="$allTimeNodeList">
					<xsl:variable name="time" select="."/>
					<xsl:variable name="position" select="position() - 1"/>
					<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
						<th>
				Vastus (<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="$time/@value"/>
							</xsl:call-template>)
			  </th>
					</xsl:if>
				</xsl:for-each>
			</tr>
		</thead>
		<!-- väärtused -->
		<xsl:for-each select="$procedureNodeList">
			<xsl:variable name="procedure" select="."/>
			<xsl:for-each select="urn:entryRelationship/urn:observation">
				<xsl:variable name="param" select="."/>
				<xsl:variable name="spec">
					<xsl:value-of select="urn:referenceRange/urn:observationRange/urn:text"/>
					<xsl:for-each select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:desc">
						<xsl:text> </xsl:text>
						<xsl:value-of select="."/>
					</xsl:for-each>
				</xsl:variable>
				<tr>
					<td title="Printimiseks märgista kast" style="word-wrap:break-word">
						<input id="check-analysis-row-{position()}" type="checkbox" class="analysis-row-checkbox analysis-checkbox"/>
						<label for="check-analysis-row-{position()}" class="nonselectable"/>
					</td>
					<td style="text-align:left;word-wrap:break-word;" title="{urn:code/@displayName}">
						<section>
							<xsl:value-of select="$procedure/urn:code/@displayName"/>
						</section>
					</td>
					<td style="text-align:left;word-wrap:break-word;">
						<section>
							<xsl:choose>
								<xsl:when test="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName">
									<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code"/>
								</xsl:otherwise>
							</xsl:choose>
						</section>
					</td>
					<td style="text-align:left;word-wrap:break-word;">
						<section>
							<xsl:value-of select="$spec"/>
						</section>
					</td>
					<xsl:for-each select="$allTimeNodeList">
						<xsl:variable name="time" select="."/>
						<xsl:variable name="position" select="position() - 1"/>
						<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
							<td title="{$spec}">
								<xsl:value-of select="$param/urn:entryRelationship/urn:observation[urn:effectiveTime/@value = $time/@value]/urn:value"/>
								<!--parandus 13.04.2017-->
								<xsl:value-of select="$param[urn:effectiveTime/@value = $time/@value]/urn:value"/>
							</td>
						</xsl:if>
					</xsl:for-each>
				</tr>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Analüüsid">
		<xsl:variable name="data" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']"/>
		<div id="analysis-block" class="data-block">
			<a id="part-analyysid" class="bookmarklink"/>
			<hr/>
			<a id="show-ref-link" class="right hide-in-print top-margin">
				<b class="toggle-link" status_text="Näita Referentsväärtusi ja ühikuid;Peida referentsväärtused ja ühikud">Näita Referentsväärtusi ja ühikuid</b>
			</a>
			<h2>Analüüsid</h2>
			<fieldset id="set1" style="border: 0px;">
				<!-- vajalik referentsvaartuse hoveriks -->
				<div id="analysis-container">
					<div id="analysis-table-container" class="sample">
						<table id="analysis-table" class="white-table">
							<thead>
								<tr>
									<td title="Vali kõik kuupäevad printimiseks">
										<input id="check-analysis-all-col" type="checkbox" class="analysis-checkbox"/>
										<label for="check-analysis-all-col" class="nonselectable"/>
									</td>
									<td/>
									<td/>
									<td/>
									<!-- $allTimeNodeList distinct -->
									<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime[generate-id(@value) = generate-id(key('TimeKey',@value)[1]/@value)]]">
										<td title="Printimiseks märgista kast">
											<input id="check-analysis-col-{position()}" type="checkbox" class="analysis-col-checkbox analysis-checkbox"/>
											<label for="check-analysis-col-{position()}" class="nonselectable"/>
										</td>
									</xsl:for-each>
								</tr>
								<tr>
									<th title="Vali kõik analüüsid printimiseks">
										<input id="check-analysis-all-row" type="checkbox" class="analysis-checkbox"/>
										<label for="check-analysis-all-row" class="nonselectable"/>
									</th>
									<th>Analüüs</th>
									<th>Parameeter</th>
									<th>Referentsväärtus ja ühik</th>
									<xsl:call-template name="AllTimes"/>
								</tr>
							</thead>
							<!--Kõik unikaalsed analüüsid-->
							<xsl:for-each select="$data/urn:entry[urn:procedure/urn:code[generate-id(@code) = generate-id(key('AnalysisKey',@code)[1]/@code)]]">
								<xsl:sort select="urn:procedure/urn:code/@displayName"/>
								<xsl:variable name="ThisAnalysis" select="urn:procedure/urn:code/@code"/>
								<xsl:variable name="ThisAnalysisName" select="urn:procedure/urn:code/@displayName"/>
								<xsl:choose>
									<!--Kui parameeter puudub-->
									<xsl:when test="urn:procedure/urn:entryRelationship/urn:observation/urn:code/@code='ANA'">
										<xsl:variable name="spec">
											<xsl:call-template name="Referents">
												<xsl:with-param name="ref" select="urn:procedure/urn:entryRelationship/urn:observation/urn:referenceRange/urn:observationRange/urn:value"/>
											</xsl:call-template>
										</xsl:variable>
										<tr>
											<td title="Printimiseks märgista kast" style="word-wrap:break-word">
												<input id="check-analysis-row-{position()}" type="checkbox" class="analysis-row-checkbox analysis-checkbox"/>
												<label for="check-analysis-row-{position()}" class="nonselectable"/>
											</td>
											<td>
												<section>
													<xsl:value-of select="$ThisAnalysisName"/>
												</section>
											</td>
											<td>
											</td>
											<td>
												<section>
													<xsl:value-of select="$spec"/>
												</section>
											</td>
											<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime[generate-id(@value) = generate-id(key('TimeKey',@value)[1]/@value)]]">
												<xsl:sort select="urn:procedure/urn:effectiveTime/@value"/>
												<xsl:variable name="ThisTime" select="urn:procedure/urn:effectiveTime/@value"/>
												<td title="{$spec}">
													<xsl:for-each select="$data/urn:entry">
														<xsl:if test="urn:procedure/urn:code/@code = $ThisAnalysis">
															<xsl:if test="urn:procedure/urn:effectiveTime/@value = $ThisTime">
																<span>
																	<xsl:call-template name="LaboriVäärtus">
																		<xsl:with-param name="andmed" select="urn:procedure/urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:value"/>
																		<xsl:with-param name="kuva" select="'true'"/>
																	</xsl:call-template>
																</span>
																<hr class="analysis-cell-divider"/>
															</xsl:if>
														</xsl:if>
													</xsl:for-each>
												</td>
											</xsl:for-each>
										</tr>
									</xsl:when>
									<!--Kui parameeter on olemas-->
									<xsl:otherwise>
										<xsl:for-each select="$data/urn:entry/urn:procedure/urn:entryRelationship/urn:observation[urn:code[generate-id(@code) = generate-id(key('ParamKey',@code)[1]/@code)]]">
											<xsl:sort select="urn:code/@displayName"/>
											<xsl:variable name="ThisParameter" select="urn:code/@code"/>
											<xsl:variable name="ThisParameterName" select="urn:code/@displayName"/>
											<xsl:variable name="spec">
												<xsl:call-template name="Referents">
													<xsl:with-param name="ref" select="urn:referenceRange/urn:observationRange/urn:value"/>
												</xsl:call-template>
											</xsl:variable>
											<xsl:if test="$data/urn:entry/urn:procedure[urn:code/@code = $ThisAnalysis]/urn:entryRelationship/urn:observation[urn:code/@code = $ThisParameter]">
												<tr>
													<td title="Vali kõik analüüsid printimiseks">
														<input id="check-analysis-all-row-{position()}" type="checkbox" class="analysis-row-checkbox analysis-checkbox"/>
														<label for="check-analysis-all-row-{position()}" class="nonselectable"/>
													</td>
													<td>
														<section>
															<xsl:value-of select="$ThisAnalysisName"/>
														</section>
													</td>
													<td>
														<section>
															<xsl:value-of select="$ThisParameterName"/>
														</section>
													</td>
													<td>
														<section>
															<xsl:value-of select="$spec"/>
														</section>
													</td>
													<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime[generate-id(@value) = generate-id(key('TimeKey',@value)[1]/@value)]]">
														<xsl:sort select="urn:procedure/urn:effectiveTime/@value"/>
														<xsl:variable name="ThisTime" select="urn:procedure/urn:effectiveTime/@value"/>
														<td title="{$spec}">
															<xsl:for-each select="$data/urn:entry">
																<xsl:if test="urn:procedure/urn:code/@code = $ThisAnalysis">
																	<xsl:if test="urn:procedure/urn:effectiveTime/@value = $ThisTime">
																		<xsl:for-each select="urn:procedure/urn:entryRelationship">
																			<xsl:if test="urn:observation/urn:code/@code = $ThisParameter">
																				<xsl:if test="urn:observation/urn:code/@code = $ThisParameter">
																					<span>
																						<xsl:call-template name="LaboriVäärtus">
																							<xsl:with-param name="andmed" select="urn:observation/urn:entryRelationship/urn:observation/urn:value"/>
																							<xsl:with-param name="kuva" select="'true'"/>
																						</xsl:call-template>
																					</span>
																					<hr class="analysis-cell-divider"/>
																				</xsl:if>
																			</xsl:if>
																		</xsl:for-each>
																	</xsl:if>
																</xsl:if>
															</xsl:for-each>
														</td>
													</xsl:for-each>
												</tr>
											</xsl:if>
										</xsl:for-each>
									</xsl:otherwise>
								</xsl:choose>
							</xsl:for-each>
						</table>
						<!-- table_analysis_values lõpp -->
					</div>
					<!-- div_analysis_values -->
				</div>
			</fieldset>
		</div>
	</xsl:template>
	<xsl:template name="AllTimes">
		<xsl:variable name="data" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']"/>
		<!--
		<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime/@value[generate-id() = generate-id(key('TimeKey',.)[1])]]">
		-->
		<xsl:for-each select="$data/urn:entry[urn:procedure/urn:effectiveTime[generate-id(@value) = generate-id(key('TimeKey',@value)[1]/@value)]]">
			<xsl:sort select="urn:procedure/urn:effectiveTime/@value"/>
			<th>Vastus (<xsl:call-template name="Kuupäev">
					<xsl:with-param name="kuupäev" select="urn:procedure/urn:effectiveTime/@value"/>
				</xsl:call-template>)				
			</th>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="LaboriVäärtus">
		<xsl:param name="andmed"/>
		<xsl:param name="kuva"/>
		<xsl:choose>
			<xsl:when test="$andmed/@value">
				<xsl:value-of select="$andmed/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/@displayName and $kuva='true'">
				<xsl:value-of select="$andmed/@displayName"/>
			</xsl:when>
			<xsl:when test="$andmed/@code">
				<xsl:value-of select="$andmed/@code"/>
			</xsl:when>
			<!-- lisa algus-->
			<xsl:when test="$andmed/urn:high/@value or $andmed/urn:low/@value">
				<xsl:if test="$andmed/urn:high/@value">
					<xsl:text> &lt;</xsl:text>
					<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive='true'">
						<xsl:text>=</xsl:text>
					</xsl:if>
					<xsl:value-of select="$andmed/urn:high/@value"/>
				</xsl:if>
				<xsl:if test="$andmed/urn:low/@value">
					<xsl:text> &gt;</xsl:text>
					<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive='true'">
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
				<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive='true'">
					<xsl:text>=</xsl:text>
				</xsl:if>
				<xsl:value-of select="$andmed/urn:numerator/urn:high/@value"/>
				<xsl:text>:</xsl:text>
				<xsl:value-of select="$andmed/urn:denominator/urn:high/@value"/>
			</xsl:when>
			<xsl:when test="$andmed/urn:numerator/urn:low/@value and $andmed/urn:denominator/urn:low/@value">
				<xsl:text>&gt;</xsl:text>
				<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive='true'">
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
				<xsl:if test="$ref/urn:low/@inclusive='true' or $ref/urn:numerator/urn:high/@inclusive='true' or $ref/urn:numerator/urn:low/@inclusive='true' ">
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
				<xsl:if test="$ref/urn:high/@inclusive='true' or $ref/urn:numerator/urn:high/@inclusive='true' or $ref/urn:numerator/urn:low/@inclusive='true' ">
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
		<xsl:value-of select="$ref/@unit"/>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="ImmuniseerimineVana">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']/urn:entry/urn:procedure">
			<div class="data-block print-toggle">
				<a id="part-imm" class="bookmarklink"/>
				<hr/>
				<table class="small-table right top-margin">
					<xsl:for-each select="urn:performer/urn:assignedEntity/urn:assignedPerson/urn:name">
						<tr>
							<td>
								<b>Immuniseerija: </b>
								<span>
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="."/>
									</xsl:call-template>
									<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
										<xsl:text> (</xsl:text>
										<xsl:value-of select="@extension"/>
										<xsl:text>)</xsl:text>
									</xsl:for-each>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
						<tr>
							<td>
								<b>Eriala: </b>
								<span>
									<xsl:value-of select="@extension"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="@assigningAuthorityName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
						<tr>
							<td>
								<b>Vaktsiin: </b>
								<xsl:value-of select="@code"/>
								<xsl:text> - </xsl:text>
								<xsl:value-of select="@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:lotNumberText">
						<tr>
							<td>
								<b>Partii nr: </b>
								<span>
									<xsl:value-of select="."/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:doseQuantity">
						<tr>
							<td>
								<b>Annus: </b>
								<span>
									<xsl:value-of select="@value"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="@unit"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:code[@code='IMM']/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.43.')]">
						<tr class="show-cell-in-print">
							<td>
								<b>Vanusegrupp: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
				<h2>Immuniseerimine 
					<span>
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
						</xsl:call-template>
					</span>
				</h2>
				<xsl:for-each select="urn:methodCode">
					<span class="blue-text">
						<b>
							<xsl:value-of select="@displayName"/>
							<xsl:if test="position() != last()">
								<xsl:text>, </xsl:text>
							</xsl:if>
						</b>
					</span>
				</xsl:for-each>
				<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='DGN']">
					<table class="white-table">
						<thead>
							<tr class="sub-header">
								<td colspan="3">Kõrvalnähud</td>
							</tr>
							<tr>
								<th>Kuupäev</th>
								<th>Kõrvalnäht</th>
								<th>Märkija</th>
							</tr>
						</thead>	
						<tr>
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:for-each select="urn:value">
									<p>
										<b>
											<xsl:value-of select="@code"/>
										</b>
										<span>
											<xsl:text> - </xsl:text>
											<xsl:value-of select="@displayName"/>
										</span>
									</p>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:performer/urn:assignedEntity">
									<xsl:for-each select="urn:assignedPerson/urn:name">
										<xsl:call-template name="Nimi">
											<xsl:with-param name="nimi" select="."/>
										</xsl:call-template>
										<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
										<br/>
										<xsl:for-each select="../../ext:asLicencedEntity/ext:id">
											<xsl:text> Eriala </xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text> - </xsl:text>
											<xsl:value-of select="@assigningAuthorityName"/>
										</xsl:for-each>
									</xsl:for-each>
								</xsl:for-each>
							</td>
						</tr>
					</table>
				</xsl:for-each>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Immuniseerimine">
		<div class="data-block print-toggle">
			<a id="part-imm" class="bookmarklink"/>
			<hr/>
			<h2>Immuniseerimine</h2>
			<table class="white-table">
				<thead>
					<tr>
						<th>Immuniseerimise kuupäev</th>
						<th>Mille vastu immuniseeriti</th>
						<th>Immuunpreparaat</th>
						<th>Partii number</th>
						<th>Manustatud annus</th>
						<th>Manustamise kordsus</th>
						<th>Järgmine immuniseerimine alates</th>
						<th class="hide-in-print table-text-center w-12">
							<a class="list-link toggle-link" block_name="immuniseerimine" status_text="Vaata kirjeldust;Peida kirjeldus">Vaata kirjeldust</a>
						</th>
					</tr>
				</thead>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']/urn:entry">
					<xsl:variable name="index" select="position()"/>
					<tr class="info-row">
						<td>
							<xsl:call-template name="Kuupäev">
								<xsl:with-param name="kuupäev" select="urn:procedure/urn:effectiveTime/@value"/>
							</xsl:call-template>
						</td>
						<td>
							<xsl:for-each select="urn:procedure/urn:methodCode">
								<xsl:value-of select="@displayName"/>
								<xsl:if test="position() != last()">
									<xsl:text>, </xsl:text>
								</xsl:if>
							</xsl:for-each>
						</td>
						<td>
							<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:name"/>
						</td>
						<td>
							<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:lotNumberText"/>
						</td>
						<td>
							<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:doseQuantity/@value"/>
							<xsl:text> </xsl:text>
							<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:doseQuantity/@unit"/>
						</td>
						<td>
							<!--<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:rateQuantity/@value"/>-->
							<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:sequenceNumber/@value"/>
						</td>
						<td>
							<xsl:choose>
								<xsl:when test="urn:procedure/urn:entryRelationship[2]/urn:procedure/urn:text">
									<xsl:value-of select="urn:procedure/urn:entryRelationship[2]/urn:procedure/urn:text"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:procedure/urn:entryRelationship[2]/urn:procedure/urn:effectiveTime/@value"/>
									</xsl:call-template>
								</xsl:otherwise>
							</xsl:choose>
						</td>
						<td class="hide-in-print table-text-center">
							<input id="check-immuniseerimine-{$index}" type="checkbox" class="immuniseerimine-checkbox regular-checkbox opening-checkbox"/>
							<label for="check-immuniseerimine-{$index}" class="nonselectable"/>
						</td>
					</tr>
					<tr class="tr-open">
						<td colspan="8">
							<div id="div-immuniseerimine-{$index}" class="show-in-print immuniseerimine-openable openable">
								<p>
									<b>ATC kood ja toimeaine(d): </b>
									<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@code"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="urn:procedure/urn:entryRelationship[1]/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code/@displayName"/>
								</p>
								<p>
									<b>Immuniseerija: </b>
									<xsl:value-of select="urn:procedure/urn:performer/urn:assignedEntity/urn:assignedPerson/urn:name/urn:given"/>
									<xsl:text> </xsl:text>
									<xsl:value-of select="urn:procedure/urn:performer/urn:assignedEntity/urn:assignedPerson/urn:name/urn:family"/>
									<xsl:text> (</xsl:text>
									<xsl:value-of select="urn:procedure/urn:performer/urn:assignedEntity/urn:id/@extension"/>
									<xsl:text>)</xsl:text>
									<br/>
									<b>Eriala: </b>
									<xsl:value-of select="urn:procedure/urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id/@extension"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="urn:procedure/urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id/@assigningAuthorityName"/>
								</p>
							</div>
						</td>
					</tr>
				</xsl:for-each>
			</table>
		</div>
	</xsl:template>
	<xsl:template name="SideEffects">
		<div class="data-block print-toggle">
			<hr/>
			<h2>Kõrvalnähud</h2>
			<table class="white-table">
				<thead>
					<tr>
						<th>Kõrvalnähu ilmnemise kuupäev</th>
						<th>Kõrvalnäht</th>
						<th>Kõrvalnähu diagnoosija</th>
					</tr>
				</thead>
				<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']/urn:entry/urn:procedure/urn:entryRelationship">
					<xsl:if test="urn:observation/urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.5.')]">
						<tr class="info-row">
							<td>
								<xsl:call-template name="Kuupäev">
									<xsl:with-param name="kuupäev" select="urn:observation/urn:effectiveTime/@value"/>
								</xsl:call-template>
							</td>
							<td>
								<xsl:for-each select="urn:observation/urn:value">
									<p>
										<b>
											<xsl:value-of select="@code"/>
										</b>
										<span>
											<xsl:text> - </xsl:text>
											<xsl:value-of select="@displayName"/>
										</span>
									</p>
								</xsl:for-each>
							</td>
							<td>
								<xsl:for-each select="urn:observation/urn:performer/urn:assignedEntity">
									<xsl:for-each select="urn:assignedPerson/urn:name">
										<xsl:call-template name="Nimi">
											<xsl:with-param name="nimi" select="."/>
										</xsl:call-template>
										<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
										<br/>
										<xsl:for-each select="../../ext:asLicencedEntity/ext:id">
											<xsl:text> Eriala </xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text> - </xsl:text>
											<xsl:value-of select="@assigningAuthorityName"/>
										</xsl:for-each>
									</xsl:for-each>
								</xsl:for-each>
							</td>
						</tr>
					</xsl:if>
				</xsl:for-each>
			</table>
		</div>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Töökorraldus">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='WORK']">
			<div class="data-block print-toggle">
				<hr/>
				<table class="white-table">
					<thead>
						<tr class="sub-header">
							<td colspan="5">
								Töökorralduse ja/või töökeskkonna ajutise või alalise muutmise vajadus, põhjus
							</td>
						</tr>
						<tr>
							<th>Liik</th>
							<th>Põhjus</th>
							<th>Vajadus</th>
							<th>Alates</th>
							<th>Kuni</th>
						</tr>
					</thead>
					<xsl:for-each select="urn:entry/urn:observation">
						<tr>
							<td>
								<xsl:value-of select="urn:interpretationCode/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.30.') or starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.28.')]/@displayName"/>
							</td>
							<td>
								<xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.31.') or starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.29.')]/@displayName"/>
							</td>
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
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="VäljastatudDokumendid">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DOC']">
			<div class="data-block print-toggle">
				<hr/>
				<h2>Väljastatud dokumendid</h2>
				<xsl:if test="urn:entry/urn:act[urn:code/@code='CIW']">
					<table class="white-table no-bottom-margin">
						<thead>
							<tr class="sub-header">
								<td colspan="4">Töövõimetuslehed</td>
							</tr>
							<tr>
								<th>TVL Liik</th>
								<th>Number</th>
								<th>Algus</th>
								<th>Lõpp</th>
							</tr>
						</thead>
						<xsl:for-each select="urn:entry/urn:act[urn:code/@code='CIW']">
							<xsl:for-each select="urn:entryRelationship">
								<tr>
									<td>
										<xsl:if test="position()=1">
											<xsl:value-of select="../urn:reference/urn:externalDocument/urn:code/urn:qualifier/urn:value/@displayName"/>
										</xsl:if>
									</td>
									<td>
										<xsl:if test="position()=1">
											<xsl:value-of select="../urn:reference/urn:externalDocument/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]/@extension"/>
										</xsl:if>
									</td>
									<td>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:act/urn:effectiveTime/urn:low/@value"/>
										</xsl:call-template>
									</td>
									<td>
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="urn:act/urn:effectiveTime/urn:high/@value"/>
										</xsl:call-template>
									</td>
								</tr>
							</xsl:for-each>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:if test="urn:entry/urn:act[urn:code/@code='INFO']">
					<table class="white-table no-bottom-margin">
						<thead>
							<tr class="sub-header">
								<td colspan="4">Teatised</td>
							</tr>
							<tr>
								<th>Kuupäev</th>
								<th>Number</th>
								<th>Nimetus</th>
								<th>Väljastatud</th>
							</tr>
						</thead>
						<xsl:for-each select="urn:entry/urn:act[urn:code/@code='INFO']">
							<tr>
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]/@extension"/>
								</td>
								<td>
									<xsl:value-of select="urn:reference/urn:externalDocument/urn:code/urn:originalText"/>
								</td>
								<td>
									<xsl:value-of select="urn:participant/urn:participantRole/urn:playingEntity/urn:name"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
				<xsl:for-each select="urn:entry/urn:act[urn:code[@code='HEALTH']]">
					<h2 class="show-in-print sub-header">Terviseseisundi kirjeldus</h2>
					<p class="show-in-print text-content">
						<xsl:value-of select="urn:text"/>
					</p>
				</xsl:for-each>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="TevislikuSeisundiKirjeldus">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='STATE']">
			<div class="data-block show-in-print print-together print-toggle">
				<hr/>
				<h2>Seisund väljakirjutamisel</h2>
				<xsl:for-each select="urn:entry/urn:observation/urn:value">
					<p>
						<xsl:value-of select="@displayName"/>
					</p>
				</xsl:for-each>
				<xsl:for-each select="urn:text/urn:paragraph/urn:content">
					<br/>
					<p>
						<xsl:value-of select="."/>
					</p>
				</xsl:for-each>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Raviarst">
		<xsl:for-each select="urn:author">
			<div class="data-block print-together">
				<hr/>
				<xsl:for-each select="urn:assignedAuthor/urn:assignedPerson/urn:name">
					<div class="w-50 left">
						<h2 class="sub-header">Raviarst/koostaja</h2>
						<h2 class="no-top-padding">
							<span class="blue-text">
								<xsl:call-template name="Nimi">
									<xsl:with-param name="nimi" select="."/>
								</xsl:call-template>
							</span>
							<xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</xsl:for-each>
						</h2>
					</div>
				</xsl:for-each>
				<table class="small-table left top-margin">
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'tel:')]">
						<tr class="bigger-text">
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'mailto:')]">
						<tr class="bigger-text">
							<td>
								<b>Email: </b>
								<a>
									<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
									<xsl:value-of select="substring-after(@value, 'mailto:')"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
						<tr>
							<td>
								<b>Eriala: </b>
								<span>
									<xsl:value-of select="@extension"/>
									<xsl:text> - </xsl:text>
									<xsl:value-of select="@assigningAuthorityName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/urn:representedOrganization">
						<xsl:for-each select="urn:name">
							<tr>
								<td>
									<b>Tervishoiuasutus: </b>
									<span>
										<xsl:value-of select="."/>
										<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
											<xsl:text> (</xsl:text>
											<xsl:value-of select="@extension"/>
											<xsl:text>)</xsl:text>
										</xsl:for-each>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:addr">
							<tr>
								<td class="show-cell-in-print">
									<b>Aadress: </b>
									<span>
										<xsl:call-template name="Aadress">
											<xsl:with-param name="addr" select="."/>
										</xsl:call-template>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Telefon: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Email: </b>
									<span>
										<a>
											<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
											<xsl:value-of select="substring-after(@value, 'mailto:')"/>
										</a>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'fax:')]">
							<tr>
								<td class="show-cell-in-print">
									<b>Faks: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'fax:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="SuunatudEdasiRavile">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HOSP']/urn:entry/urn:encounter[urn:code/@code='NXT']/urn:performer/urn:assignedEntity/urn:representedOrganization">
			<div class="data-block print-together">
				<hr/>
				<h2 class="sub-header">Suunatud edasi ravile</h2>
				<h2 class="no-top-padding">
					<span class="blue-text">
						<xsl:for-each select="urn:name">
							<xsl:value-of select="."/>
						</xsl:for-each>
					</span>
					<xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
						<xsl:text> (</xsl:text>
						<xsl:value-of select="@extension"/>
						<xsl:text>)</xsl:text>
					</xsl:for-each>
				</h2>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Perearst">
		<xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization">
			<div class="data-block print-together">
				<hr/>
				<div class="w-50 left">
					<h2 class="sub-header">Perearst</h2>
					<h2 class="no-top-padding">
						<span class="blue-text">
							<xsl:call-template name="NimiExt">
								<xsl:with-param name="nimi" select="ext:contactParty/ext:contactPerson/ext:name"/>
							</xsl:call-template>
						</span>
						<xsl:for-each select="ext:contactParty/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
							<xsl:text> (</xsl:text>
							<xsl:value-of select="@extension"/>
							<xsl:text>)</xsl:text>
						</xsl:for-each>
					</h2>
				</div>
				<table class="small-table left top-margin">
					<xsl:for-each select="ext:contactParty/ext:telecom[starts-with(@value, 'tel:')]">
						<tr class="bigger-text">
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:contactParty/ext:telecom[starts-with(@value, 'mailto:')]">
						<tr class="bigger-text">
							<td>
								<b>Email: </b>
								<a>
									<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
									<xsl:value-of select="substring-after(@value, 'mailto:')"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:name">
						<tr>
							<td>
								<b>Praksise nimetus: </b>
								<span>
									<xsl:value-of select="."/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:contactParty/ext:telecom[starts-with(@value, 'fax:')]">
						<tr>
							<td>
								<b>Faks: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'fax:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:if test="ext:contactParty/ext:addr">
						<tr>
							<td>
								<b>Tegevuskoha aadressid: </b>
								<p class="no-top-padding">
									<xsl:for-each select="ext:contactParty/ext:addr">
										<xsl:call-template name="AadressExt">
											<xsl:with-param name="addr" select="."/>
										</xsl:call-template>
										<br/>
									</xsl:for-each>
								</p>
							</td>
						</tr>
					</xsl:if>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Patsient">
		<xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient">
			<div class="data-block print-together">
				<hr/>
				<div class="w-50 left">
					<h2 class="sub-header">Patsient</h2>
					<h2 class="no-top-padding">
						<span class="blue-text">
							<xsl:call-template name="Nimi">
								<xsl:with-param name="nimi" select="urn:name"/>
							</xsl:call-template>
						</span>
						<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
							<xsl:text> (</xsl:text>
							<xsl:value-of select="@extension"/>
							<xsl:text>)</xsl:text>
						</xsl:for-each>
					</h2>
				</div>
				<table class="small-table left top-margin">
					<xsl:for-each select="urn:administrativeGenderCode">
						<tr>
							<td class="show-cell-in-print">
								<b>Sugu: </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:birthTime">
						<tr>
							<td>
								<b>Sünniaeg: </b>
								<span>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="@value"/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="../urn:telecom[starts-with(@value, 'tel:')]">
						<tr>
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="../urn:telecom[starts-with(@value, 'mailto:')]">
						<tr>
							<td>
								<b>Email: </b>
								<a>
									<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
									<xsl:value-of select="substring-after(@value, 'mailto:')"/>
								</a>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:birthplace/urn:place/urn:addr">
						<tr>
							<td class="show-cell-in-print">
								<b>Sünnikoht: </b>
								<span>
									<xsl:call-template name="Aadress">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="../urn:addr">
						<tr>
							<td>
								<b>Elukoht: </b>
								<span>
									<xsl:call-template name="Aadress">
										<xsl:with-param name="addr" select="."/>
									</xsl:call-template>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:patientPerson/ext:asEmployment/ext:employerOrganization/ext:name">
						<tr>
							<td>
								<b>Töökoht: </b>
								<span>
									<xsl:value-of select="."/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="ext:patientPerson/ext:asEmployment/ext:jobCode">
						<tr>
							<td>
								<b>Amet: </b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
				</table>
				<xsl:if test="../../../urn:participant/urn:associatedEntity">
					<div class="shrinked-size">
						<h2>Kontaktisik:</h2>
						<xsl:for-each select="../../../urn:participant/urn:associatedEntity">
							<h2 class="textMediumSize">
								<span class="blue-text">
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="urn:associatedPerson/urn:name"/>
									</xsl:call-template>
								</span>
								<xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
									<span class="gray-color">
										<xsl:text> (</xsl:text>
										<xsl:value-of select="@extension"/>
										<xsl:text>)</xsl:text>
									</span>
								</xsl:for-each>
							</h2>
							<xsl:for-each select="urn:code">
								<h2>Seos patsiendiga: <span>
										<xsl:value-of select="@displayName"/>
									</span>
								</h2>
							</xsl:for-each>
							<xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
								<h2>Telefon: <span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</h2>
							</xsl:for-each>
						</xsl:for-each>
					</div>
				</xsl:if>
				<xsl:if test="urn:guardian">
					<div class="shrinked-size">
						<h2>Eestkostja:</h2>
						<xsl:for-each select="urn:guardian">
							<h2 class="textMediumSize">
								<span class="blue-text">
									<xsl:call-template name="Nimi">
										<xsl:with-param name="nimi" select="urn:guardianPerson/urn:name"/>
									</xsl:call-template>
								</span>
								<xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
									<span class="gray-color">
										<xsl:text> (</xsl:text>
										<xsl:value-of select="@extension"/>
										<xsl:text>)</xsl:text>
									</span>
								</xsl:for-each>
							</h2>
							<xsl:for-each select="urn:code">
								<h2>Seos patsiendiga: <xsl:value-of select="@displayName"/>
								</h2>
							</xsl:for-each>
						</xsl:for-each>
					</div>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="DokumendiAndmed">
		<div class="data-block show-in-print print-together">
			<hr/>
			<xsl:for-each select="urn:effectiveTime">
				<p>
					<b>Dokument koostatud </b>
					<xsl:call-template name="Kuupäev">
						<xsl:with-param name="kuupäev" select="@value"/>
					</xsl:call-template>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:languageCode">
				<p>Dokumendi keel: <xsl:value-of select="@code"/>
				</p>
			</xsl:for-each>
			<xsl:for-each select="urn:confidentialityCode">
				<p>Konfidentsiaalsus:</p>
				<table class="small-table">
					<tr>
						<td>
							<b>Patsiendile: </b>
							<xsl:value-of select="@displayName"/>
						</td>
					</tr>
					<xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.37.')]">
						<tr>
							<td>
								<b>Eestkostjale/usaldusisikule: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.39.')]">
						<tr>
							<td>
								<b>Tervishoiutöötajale: </b>
								<xsl:value-of select="@displayName"/>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</xsl:for-each>
			<hr/>
			<xsl:for-each select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name">
				<div class="print-toggle">
					<h2>Vastutaja</h2>
					<h2 class="no-top-padding">
						<span class="blue-text">
							<xsl:value-of select="."/>
						</span>
						<xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
							<span>
								<xsl:text> (</xsl:text>
								<xsl:value-of select="@extension"/>
								<xsl:text>)</xsl:text>
							</span>
						</xsl:for-each>
					</h2>
				</div>
			</xsl:for-each>
		</div>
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
	<xsl:template name="NimiExt">
		<xsl:param name="nimi"/>
		<xsl:for-each select="$nimi">
			<xsl:choose>
				<xsl:when test="ext:given">
					<xsl:value-of select="ext:given"/>
					<xsl:text> </xsl:text>
					<xsl:value-of select="ext:family"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="Aadress">
		<xsl:param name="addr"/>
		<!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
		<!--
		<xsl:choose>
			<xsl:when test="$addr/urn:streetAddressLine">
				<xsl:value-of select="$addr/urn:streetAddressLine"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="aadress">
					<xsl:for-each select="$addr/urn:streetName">
						<item>
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:houseNumber">
						<item separator=" ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:additionalLocator">
						<item separator="-">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:censusTract">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:precinct">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:city">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:county">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:postalCode">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/urn:country">
						<xsl:choose>
							<xsl:when test="text() = 'EST'">
								<item separator=", ">Eesti</item>
							</xsl:when>
							<xsl:otherwise>
								<item separator=", ">
									<xsl:value-of select="."/>
								</item>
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
		</xsl:choose>-->
		<xsl:if test="urn:streetAddressLine/text()">
			<xsl:value-of select="urn:streetAddressLine"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:streetName/text() or urn:streetNameBase/text() or urn:censusTract/text()">
			<xsl:value-of select="urn:censusTract"/>
			<xsl:value-of select="urn:streetNameBase"/>
			<xsl:if test="urn:streetName/text() and urn:censusTract/text()">
				<xsl:text>,</xsl:text>
			</xsl:if>
			<xsl:value-of select="urn:streetName"/>
			<xsl:if test="urn:houseNumber">
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:value-of select="urn:houseNumber"/>
			<xsl:choose>
				<xsl:when test="urn:additionalLocator">
					<xsl:text>-</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="urn:additionalLocator/text()">
			<xsl:value-of select="urn:additionalLocator"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country or urn:censusTract">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:precinct/text()">
			<xsl:value-of select="urn:precinct"/>
			<xsl:if test="urn:city or urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:city/text()">
			<xsl:value-of select="urn:city"/>
			<xsl:if test="urn:county or urn:postalCode or urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:postalCode/text()">
			<xsl:value-of select="urn:postalCode"/>
			<xsl:choose>
				<xsl:when test="urn:county">
					<xsl:text> </xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="urn:county">
			<xsl:value-of select="urn:county"/>
			<xsl:if test="urn:direction or urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:direction/text()">
			<xsl:text/>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text/>
			<xsl:value-of select="urn:direction/text()"/>
			<xsl:if test="urn:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="urn:country">
			<xsl:choose>
				<xsl:when test="urn:country='EST'">
					<xsl:text>Eesti</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="urn:country"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template>
	<!-- tpl:START -->
	<xsl:template name="AadressExt">
		<xsl:param name="addr"/>
		<!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
		<!--
		<xsl:choose>
			<xsl:when test="$addr/ext:streetAddressLine">
				<xsl:value-of select="$addr/ext:streetAddressLine"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="aadress">
					<xsl:for-each select="$addr/ext:streetName">
						<item>
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:houseNumber">
						<item separator=" ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:additionalLocator">
						<item separator="-">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:censusTract">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:precinct">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:city">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:county">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:postalCode">
						<item separator=", ">
							<xsl:value-of select="."/>
						</item>
					</xsl:for-each>
					<xsl:for-each select="$addr/ext:country">
						<xsl:choose>
							<xsl:when test="text() = 'EST'">
								<item separator=", ">Eesti</item>
							</xsl:when>
							<xsl:otherwise>
								<item separator=", ">
									<xsl:value-of select="."/>
								</item>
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
		</xsl:choose>-->
		<xsl:if test="ext:streetAddressLine/text()">
			<xsl:value-of select="ext:streetAddressLine"/>
			<xsl:if test="ext:city or ext:county or ext:postalCode or ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:streetName/text() or ext:streetNameBase/text() or ext:censusTract/text()">
			<xsl:value-of select="ext:censusTract"/>
			<xsl:value-of select="ext:streetNameBase"/>
			<xsl:if test="ext:streetName/text() and ext:censusTract/text()">
				<xsl:text>,</xsl:text>
			</xsl:if>
			<xsl:value-of select="ext:streetName"/>
			<xsl:if test="ext:houseNumber">
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:value-of select="ext:houseNumber"/>
			<xsl:choose>
				<xsl:when test="ext:additionalLocator">
					<xsl:text>-</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="ext:additionalLocator/text()">
			<xsl:value-of select="ext:additionalLocator"/>
			<xsl:if test="ext:city or ext:county or ext:postalCode or ext:direction or ext:country or ext:censusTrac">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:precinct/text()">
			<xsl:value-of select="ext:precinct"/>
			<xsl:if test="ext:city or ext:county or ext:postalCode or ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:city/text()">
			<xsl:value-of select="ext:city"/>
			<xsl:if test="ext:county or ext:postalCode or ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:postalCode/text()">
			<xsl:value-of select="ext:postalCode"/>
			<xsl:choose>
				<xsl:when test="ext:county">
					<xsl:text> </xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>,</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if test="ext:county">
			<xsl:value-of select="ext:county"/>
			<xsl:if test="ext:direction or ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:direction/text()">
			<xsl:text/>
			<span class="rowTitle">GPS koordinaadid:</span>
			<xsl:text/>
			<xsl:value-of select="ext:direction/text()"/>
			<xsl:if test="ext:country">
				<xsl:text>,</xsl:text>
			</xsl:if>
		</xsl:if>
		<xsl:if test="ext:country">
			<xsl:choose>
				<xsl:when test="ext:country='EST'">
					<xsl:text>Eesti</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="ext:country"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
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
</xsl:stylesheet>
