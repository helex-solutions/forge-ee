<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:urn="urn:hl7-org:v3" xmlns:mif="urn:hl7-org:v3/mif" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:ext="urn:hl7-EE-DL-Ext:v1" xmlns:msxsl="urn:schemas-microsoft-com:xslt" xmlns:exsl="http://exslt.org/common" extension-element-prefixes="exsl">
	<xsl:output method="html" version="1.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>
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
				<title>Vastus saatekirjale</title>
				<meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
				<meta http-equiv="X-UA-Compatible" content="IE=Edge" />				
				<script type="text/javascript">
					<xsl:text disable-output-escaping="yes"><![CDATA[
              /* jQuery JavaScript Library v1.5.2 */
              (function (a, b) { function ci(a) { return d.isWindow(a) ? a : a.nodeType === 9 ? a.defaultView || a.parentWindow : !1 } function cf(a) { if (!b_[a]) { var b = d("<" + a + ">").appendTo("body"), c = b.css("display"); b.remove(); if (c === "none" || c === "") c = "block"; b_[a] = c } return b_[a] } function ce(a, b) { var c = {}; d.each(cd.concat.apply([], cd.slice(0, b)), function () { c[this] = a }); return c } function b$() { try { return new a.ActiveXObject("Microsoft.XMLHTTP") } catch (b) { } } function bZ() { try { return new a.XMLHttpRequest } catch (b) { } } function bY() { d(a).unload(function () { for (var a in bW) bW[a](0, 1) }) } function bS(a, c) { a.dataFilter && (c = a.dataFilter(c, a.dataType)); var e = a.dataTypes, f = {}, g, h, i = e.length, j, k = e[0], l, m, n, o, p; for (g = 1; g < i; g++) { if (g === 1) for (h in a.converters) typeof h === "string" && (f[h.toLowerCase()] = a.converters[h]); l = k, k = e[g]; if (k === "*") k = l; else if (l !== "*" && l !== k) { m = l + " " + k, n = f[m] || f["* " + k]; if (!n) { p = b; for (o in f) { j = o.split(" "); if (j[0] === l || j[0] === "*") { p = f[j[1] + " " + k]; if (p) { o = f[o], o === !0 ? n = p : p === !0 && (n = o); break } } } } !n && !p && d.error("No conversion from " + m.replace(" ", " to ")), n !== !0 && (c = n ? n(c) : p(o(c))) } } return c } function bR(a, c, d) { var e = a.contents, f = a.dataTypes, g = a.responseFields, h, i, j, k; for (i in g) i in d && (c[g[i]] = d[i]); while (f[0] === "*") f.shift(), h === b && (h = a.mimeType || c.getResponseHeader("content-type")); if (h) for (i in e) if (e[i] && e[i].test(h)) { f.unshift(i); break } if (f[0] in d) j = f[0]; else { for (i in d) { if (!f[0] || a.converters[i + " " + f[0]]) { j = i; break } k || (k = i) } j = j || k } if (j) { j !== f[0] && f.unshift(j); return d[j] } } function bQ(a, b, c, e) { if (d.isArray(b) && b.length) d.each(b, function (b, f) { c || bs.test(a) ? e(a, f) : bQ(a + "[" + (typeof f === "object" || d.isArray(f) ? b : "") + "]", f, c, e) }); else if (c || b == null || typeof b !== "object") e(a, b); else if (d.isArray(b) || d.isEmptyObject(b)) e(a, ""); else for (var f in b) bQ(a + "[" + f + "]", b[f], c, e) } function bP(a, c, d, e, f, g) { f = f || c.dataTypes[0], g = g || {}, g[f] = !0; var h = a[f], i = 0, j = h ? h.length : 0, k = a === bJ, l; for (; i < j && (k || !l) ; i++) l = h[i](c, d, e), typeof l === "string" && (!k || g[l] ? l = b : (c.dataTypes.unshift(l), l = bP(a, c, d, e, l, g))); (k || !l) && !g["*"] && (l = bP(a, c, d, e, "*", g)); return l } function bO(a) { return function (b, c) { typeof b !== "string" && (c = b, b = "*"); if (d.isFunction(c)) { var e = b.toLowerCase().split(bD), f = 0, g = e.length, h, i, j; for (; f < g; f++) h = e[f], j = /^\+/.test(h), j && (h = h.substr(1) || "*"), i = a[h] = a[h] || [], i[j ? "unshift" : "push"](c) } } } function bq(a, b, c) { var e = b === "width" ? bk : bl, f = b === "width" ? a.offsetWidth : a.offsetHeight; if (c === "border") return f; d.each(e, function () { c || (f -= parseFloat(d.css(a, "padding" + this)) || 0), c === "margin" ? f += parseFloat(d.css(a, "margin" + this)) || 0 : f -= parseFloat(d.css(a, "border" + this + "Width")) || 0 }); return f } function bc(a, b) { b.src ? d.ajax({ url: b.src, async: !1, dataType: "script" }) : d.globalEval(b.text || b.textContent || b.innerHTML || ""), b.parentNode && b.parentNode.removeChild(b) } function bb(a) { return "getElementsByTagName" in a ? a.getElementsByTagName("*") : "querySelectorAll" in a ? a.querySelectorAll("*") : [] } function ba(a, b) { if (b.nodeType === 1) { var c = b.nodeName.toLowerCase(); b.clearAttributes(), b.mergeAttributes(a); if (c === "object") b.outerHTML = a.outerHTML; else if (c !== "input" || a.type !== "checkbox" && a.type !== "radio") { if (c === "option") b.selected = a.defaultSelected; else if (c === "input" || c === "textarea") b.defaultValue = a.defaultValue } else a.checked && (b.defaultChecked = b.checked = a.checked), b.value !== a.value && (b.value = a.value); b.removeAttribute(d.expando) } } function _(a, b) { if (b.nodeType === 1 && d.hasData(a)) { var c = d.expando, e = d.data(a), f = d.data(b, e); if (e = e[c]) { var g = e.events; f = f[c] = d.extend({}, e); if (g) { delete f.handle, f.events = {}; for (var h in g) for (var i = 0, j = g[h].length; i < j; i++) d.event.add(b, h + (g[h][i].namespace ? "." : "") + g[h][i].namespace, g[h][i], g[h][i].data) } } } } function $(a, b) { return d.nodeName(a, "table") ? a.getElementsByTagName("tbody")[0] || a.appendChild(a.ownerDocument.createElement("tbody")) : a } function Q(a, b, c) { if (d.isFunction(b)) return d.grep(a, function (a, d) { var e = !!b.call(a, d, a); return e === c }); if (b.nodeType) return d.grep(a, function (a, d) { return a === b === c }); if (typeof b === "string") { var e = d.grep(a, function (a) { return a.nodeType === 1 }); if (L.test(b)) return d.filter(b, e, !c); b = d.filter(b, e) } return d.grep(a, function (a, e) { return d.inArray(a, b) >= 0 === c }) } function P(a) { return !a || !a.parentNode || a.parentNode.nodeType === 11 } function H(a, b) { return (a && a !== "*" ? a + "." : "") + b.replace(t, "`").replace(u, "&") } function G(a) { var b, c, e, f, g, h, i, j, k, l, m, n, o, p = [], q = [], s = d._data(this, "events"); if (a.liveFired !== this && s && s.live && !a.target.disabled && (!a.button || a.type !== "click")) { a.namespace && (n = new RegExp("(^|\\.)" + a.namespace.split(".").join("\\.(?:.*\\.)?") + "(\\.|$)")), a.liveFired = this; var t = s.live.slice(0); for (i = 0; i < t.length; i++) g = t[i], g.origType.replace(r, "") === a.type ? q.push(g.selector) : t.splice(i--, 1); f = d(a.target).closest(q, a.currentTarget); for (j = 0, k = f.length; j < k; j++) { m = f[j]; for (i = 0; i < t.length; i++) { g = t[i]; if (m.selector === g.selector && (!n || n.test(g.namespace)) && !m.elem.disabled) { h = m.elem, e = null; if (g.preType === "mouseenter" || g.preType === "mouseleave") a.type = g.preType, e = d(a.relatedTarget).closest(g.selector)[0]; (!e || e !== h) && p.push({ elem: h, handleObj: g, level: m.level }) } } } for (j = 0, k = p.length; j < k; j++) { f = p[j]; if (c && f.level > c) break; a.currentTarget = f.elem, a.data = f.handleObj.data, a.handleObj = f.handleObj, o = f.handleObj.origHandler.apply(f.elem, arguments); if (o === !1 || a.isPropagationStopped()) { c = f.level, o === !1 && (b = !1); if (a.isImmediatePropagationStopped()) break } } return b } } function E(a, c, e) { var f = d.extend({}, e[0]); f.type = a, f.originalEvent = {}, f.liveFired = b, d.event.handle.call(c, f), f.isDefaultPrevented() && e[0].preventDefault() } function y() { return !0 } function x() { return !1 } function i(a) { for (var b in a) if (b !== "toJSON") return !1; return !0 } function h(a, c, e) { if (e === b && a.nodeType === 1) { e = a.getAttribute("data-" + c); if (typeof e === "string") { try { e = e === "true" ? !0 : e === "false" ? !1 : e === "null" ? null : d.isNaN(e) ? g.test(e) ? d.parseJSON(e) : e : parseFloat(e) } catch (f) { } d.data(a, c, e) } else e = b } return e } var c = a.document, d = function () { function G() { if (!d.isReady) { try { c.documentElement.doScroll("left") } catch (a) { setTimeout(G, 1); return } d.ready() } } var d = function (a, b) { return new d.fn.init(a, b, g) }, e = a.jQuery, f = a.$, g, h = /^(?:[^<]*(<[\w\W]+>)[^>]*$|#([\w\-]+)$)/, i = /\S/, j = /^\s+/, k = /\s+$/, l = /\d/, m = /^<(\w+)\s*\/?>(?:<\/\1>)?$/, n = /^[\],:{}\s]*$/, o = /\\(?:["\\\/bfnrt]|u[0-9a-fA-F]{4})/g, p = /"[^"\\\n\r]*"|true|false|null|-?\d+(?:\.\d*)?(?:[eE][+\-]?\d+)?/g, q = /(?:^|:|,)(?:\s*\[)+/g, r = /(webkit)[ \/]([\w.]+)/, s = /(opera)(?:.*version)?[ \/]([\w.]+)/, t = /(msie) ([\w.]+)/, u = /(mozilla)(?:.*? rv:([\w.]+))?/, v = navigator.userAgent, w, x, y, z = Object.prototype.toString, A = Object.prototype.hasOwnProperty, B = Array.prototype.push, C = Array.prototype.slice, D = String.prototype.trim, E = Array.prototype.indexOf, F = {}; d.fn = d.prototype = { constructor: d, init: function (a, e, f) { var g, i, j, k; if (!a) return this; if (a.nodeType) { this.context = this[0] = a, this.length = 1; return this } if (a === "body" && !e && c.body) { this.context = c, this[0] = c.body, this.selector = "body", this.length = 1; return this } if (typeof a === "string") { g = h.exec(a); if (!g || !g[1] && e) return !e || e.jquery ? (e || f).find(a) : this.constructor(e).find(a); if (g[1]) { e = e instanceof d ? e[0] : e, k = e ? e.ownerDocument || e : c, j = m.exec(a), j ? d.isPlainObject(e) ? (a = [c.createElement(j[1])], d.fn.attr.call(a, e, !0)) : a = [k.createElement(j[1])] : (j = d.buildFragment([g[1]], [k]), a = (j.cacheable ? d.clone(j.fragment) : j.fragment).childNodes); return d.merge(this, a) } i = c.getElementById(g[2]); if (i && i.parentNode) { if (i.id !== g[2]) return f.find(a); this.length = 1, this[0] = i } this.context = c, this.selector = a; return this } if (d.isFunction(a)) return f.ready(a); a.selector !== b && (this.selector = a.selector, this.context = a.context); return d.makeArray(a, this) }, selector: "", jquery: "1.5.2", length: 0, size: function () { return this.length }, toArray: function () { return C.call(this, 0) }, get: function (a) { return a == null ? this.toArray() : a < 0 ? this[this.length + a] : this[a] }, pushStack: function (a, b, c) { var e = this.constructor(); d.isArray(a) ? B.apply(e, a) : d.merge(e, a), e.prevObject = this, e.context = this.context, b === "find" ? e.selector = this.selector + (this.selector ? " " : "") + c : b && (e.selector = this.selector + "." + b + "(" + c + ")"); return e }, each: function (a, b) { return d.each(this, a, b) }, ready: function (a) { d.bindReady(), x.done(a); return this }, eq: function (a) { return a === -1 ? this.slice(a) : this.slice(a, +a + 1) }, first: function () { return this.eq(0) }, last: function () { return this.eq(-1) }, slice: function () { return this.pushStack(C.apply(this, arguments), "slice", C.call(arguments).join(",")) }, map: function (a) { return this.pushStack(d.map(this, function (b, c) { return a.call(b, c, b) })) }, end: function () { return this.prevObject || this.constructor(null) }, push: B, sort: [].sort, splice: [].splice }, d.fn.init.prototype = d.fn, d.extend = d.fn.extend = function () { var a, c, e, f, g, h, i = arguments[0] || {}, j = 1, k = arguments.length, l = !1; typeof i === "boolean" && (l = i, i = arguments[1] || {}, j = 2), typeof i !== "object" && !d.isFunction(i) && (i = {}), k === j && (i = this, --j); for (; j < k; j++) if ((a = arguments[j]) != null) for (c in a) { e = i[c], f = a[c]; if (i === f) continue; l && f && (d.isPlainObject(f) || (g = d.isArray(f))) ? (g ? (g = !1, h = e && d.isArray(e) ? e : []) : h = e && d.isPlainObject(e) ? e : {}, i[c] = d.extend(l, h, f)) : f !== b && (i[c] = f) } return i }, d.extend({ noConflict: function (b) { a.$ = f, b && (a.jQuery = e); return d }, isReady: !1, readyWait: 1, ready: function (a) { a === !0 && d.readyWait--; if (!d.readyWait || a !== !0 && !d.isReady) { if (!c.body) return setTimeout(d.ready, 1); d.isReady = !0; if (a !== !0 && --d.readyWait > 0) return; x.resolveWith(c, [d]), d.fn.trigger && d(c).trigger("ready").unbind("ready") } }, bindReady: function () { if (!x) { x = d._Deferred(); if (c.readyState === "complete") return setTimeout(d.ready, 1); if (c.addEventListener) c.addEventListener("DOMContentLoaded", y, !1), a.addEventListener("load", d.ready, !1); else if (c.attachEvent) { c.attachEvent("onreadystatechange", y), a.attachEvent("onload", d.ready); var b = !1; try { b = a.frameElement == null } catch (e) { } c.documentElement.doScroll && b && G() } } }, isFunction: function (a) { return d.type(a) === "function" }, isArray: Array.isArray || function (a) { return d.type(a) === "array" }, isWindow: function (a) { return a && typeof a === "object" && "setInterval" in a }, isNaN: function (a) { return a == null || !l.test(a) || isNaN(a) }, type: function (a) { return a == null ? String(a) : F[z.call(a)] || "object" }, isPlainObject: function (a) { if (!a || d.type(a) !== "object" || a.nodeType || d.isWindow(a)) return !1; if (a.constructor && !A.call(a, "constructor") && !A.call(a.constructor.prototype, "isPrototypeOf")) return !1; var c; for (c in a) { } return c === b || A.call(a, c) }, isEmptyObject: function (a) { for (var b in a) return !1; return !0 }, error: function (a) { throw a }, parseJSON: function (b) { if (typeof b !== "string" || !b) return null; b = d.trim(b); if (n.test(b.replace(o, "@").replace(p, "]").replace(q, ""))) return a.JSON && a.JSON.parse ? a.JSON.parse(b) : (new Function("return " + b))(); d.error("Invalid JSON: " + b) }, parseXML: function (b, c, e) { a.DOMParser ? (e = new DOMParser, c = e.parseFromString(b, "text/xml")) : (c = new ActiveXObject("Microsoft.XMLDOM"), c.async = "false", c.loadXML(b)), e = c.documentElement, (!e || !e.nodeName || e.nodeName === "parsererror") && d.error("Invalid XML: " + b); return c }, noop: function () { }, globalEval: function (a) { if (a && i.test(a)) { var b = c.head || c.getElementsByTagName("head")[0] || c.documentElement, e = c.createElement("script"); d.support.scriptEval() ? e.appendChild(c.createTextNode(a)) : e.text = a, b.insertBefore(e, b.firstChild), b.removeChild(e) } }, nodeName: function (a, b) { return a.nodeName && a.nodeName.toUpperCase() === b.toUpperCase() }, each: function (a, c, e) { var f, g = 0, h = a.length, i = h === b || d.isFunction(a); if (e) { if (i) { for (f in a) if (c.apply(a[f], e) === !1) break } else for (; g < h;) if (c.apply(a[g++], e) === !1) break } else if (i) { for (f in a) if (c.call(a[f], f, a[f]) === !1) break } else for (var j = a[0]; g < h && c.call(j, g, j) !== !1; j = a[++g]) { } return a }, trim: D ? function (a) { return a == null ? "" : D.call(a) } : function (a) { return a == null ? "" : (a + "").replace(j, "").replace(k, "") }, makeArray: function (a, b) { var c = b || []; if (a != null) { var e = d.type(a); a.length == null || e === "string" || e === "function" || e === "regexp" || d.isWindow(a) ? B.call(c, a) : d.merge(c, a) } return c }, inArray: function (a, b) { if (b.indexOf) return b.indexOf(a); for (var c = 0, d = b.length; c < d; c++) if (b[c] === a) return c; return -1 }, merge: function (a, c) { var d = a.length, e = 0; if (typeof c.length === "number") for (var f = c.length; e < f; e++) a[d++] = c[e]; else while (c[e] !== b) a[d++] = c[e++]; a.length = d; return a }, grep: function (a, b, c) { var d = [], e; c = !!c; for (var f = 0, g = a.length; f < g; f++) e = !!b(a[f], f), c !== e && d.push(a[f]); return d }, map: function (a, b, c) { var d = [], e; for (var f = 0, g = a.length; f < g; f++) e = b(a[f], f, c), e != null && (d[d.length] = e); return d.concat.apply([], d) }, guid: 1, proxy: function (a, c, e) { arguments.length === 2 && (typeof c === "string" ? (e = a, a = e[c], c = b) : c && !d.isFunction(c) && (e = c, c = b)), !c && a && (c = function () { return a.apply(e || this, arguments) }), a && (c.guid = a.guid = a.guid || c.guid || d.guid++); return c }, access: function (a, c, e, f, g, h) { var i = a.length; if (typeof c === "object") { for (var j in c) d.access(a, j, c[j], f, g, e); return a } if (e !== b) { f = !h && f && d.isFunction(e); for (var k = 0; k < i; k++) g(a[k], c, f ? e.call(a[k], k, g(a[k], c)) : e, h); return a } return i ? g(a[0], c) : b }, now: function () { return (new Date).getTime() }, uaMatch: function (a) { a = a.toLowerCase(); var b = r.exec(a) || s.exec(a) || t.exec(a) || a.indexOf("compatible") < 0 && u.exec(a) || []; return { browser: b[1] || "", version: b[2] || "0" } }, sub: function () { function a(b, c) { return new a.fn.init(b, c) } d.extend(!0, a, this), a.superclass = this, a.fn = a.prototype = this(), a.fn.constructor = a, a.subclass = this.subclass, a.fn.init = function b(b, c) { c && c instanceof d && !(c instanceof a) && (c = a(c)); return d.fn.init.call(this, b, c, e) }, a.fn.init.prototype = a.fn; var e = a(c); return a }, browser: {} }), d.each("Boolean Number String Function Array Date RegExp Object".split(" "), function (a, b) { F["[object " + b + "]"] = b.toLowerCase() }), w = d.uaMatch(v), w.browser && (d.browser[w.browser] = !0, d.browser.version = w.version), d.browser.webkit && (d.browser.safari = !0), E && (d.inArray = function (a, b) { return E.call(b, a) }), i.test(" ") && (j = /^[\s\xA0]+/, k = /[\s\xA0]+$/), g = d(c), c.addEventListener ? y = function () { c.removeEventListener("DOMContentLoaded", y, !1), d.ready() } : c.attachEvent && (y = function () { c.readyState === "complete" && (c.detachEvent("onreadystatechange", y), d.ready()) }); return d }(), e = "then done fail isResolved isRejected promise".split(" "), f = [].slice; d.extend({ _Deferred: function () { var a = [], b, c, e, f = { done: function () { if (!e) { var c = arguments, g, h, i, j, k; b && (k = b, b = 0); for (g = 0, h = c.length; g < h; g++) i = c[g], j = d.type(i), j === "array" ? f.done.apply(f, i) : j === "function" && a.push(i); k && f.resolveWith(k[0], k[1]) } return this }, resolveWith: function (d, f) { if (!e && !b && !c) { f = f || [], c = 1; try { while (a[0]) a.shift().apply(d, f) } finally { b = [d, f], c = 0 } } return this }, resolve: function () { f.resolveWith(this, arguments); return this }, isResolved: function () { return c || b }, cancel: function () { e = 1, a = []; return this } }; return f }, Deferred: function (a) { var b = d._Deferred(), c = d._Deferred(), f; d.extend(b, { then: function (a, c) { b.done(a).fail(c); return this }, fail: c.done, rejectWith: c.resolveWith, reject: c.resolve, isRejected: c.isResolved, promise: function (a) { if (a == null) { if (f) return f; f = a = {} } var c = e.length; while (c--) a[e[c]] = b[e[c]]; return a } }), b.done(c.cancel).fail(b.cancel), delete b.cancel, a && a.call(b, b); return b }, when: function (a) { function i(a) { return function (c) { b[a] = arguments.length > 1 ? f.call(arguments, 0) : c, --g || h.resolveWith(h, f.call(b, 0)) } } var b = arguments, c = 0, e = b.length, g = e, h = e <= 1 && a && d.isFunction(a.promise) ? a : d.Deferred(); if (e > 1) { for (; c < e; c++) b[c] && d.isFunction(b[c].promise) ? b[c].promise().then(i(c), h.reject) : --g; g || h.resolveWith(h, b) } else h !== a && h.resolveWith(h, e ? [a] : []); return h.promise() } }), function () { d.support = {}; var b = c.createElement("div"); b.style.display = "none", b.innerHTML = "   <link/><table></table><a href='/a' style='color:red;float:left;opacity:.55;'>a</a><input type='checkbox'/>"; var e = b.getElementsByTagName("*"), f = b.getElementsByTagName("a")[0], g = c.createElement("select"), h = g.appendChild(c.createElement("option")), i = b.getElementsByTagName("input")[0]; if (e && e.length && f) { d.support = { leadingWhitespace: b.firstChild.nodeType === 3, tbody: !b.getElementsByTagName("tbody").length, htmlSerialize: !!b.getElementsByTagName("link").length, style: /red/.test(f.getAttribute("style")), hrefNormalized: f.getAttribute("href") === "/a", opacity: /^0.55$/.test(f.style.opacity), cssFloat: !!f.style.cssFloat, checkOn: i.value === "on", optSelected: h.selected, deleteExpando: !0, optDisabled: !1, checkClone: !1, noCloneEvent: !0, noCloneChecked: !0, boxModel: null, inlineBlockNeedsLayout: !1, shrinkWrapBlocks: !1, reliableHiddenOffsets: !0, reliableMarginRight: !0 }, i.checked = !0, d.support.noCloneChecked = i.cloneNode(!0).checked, g.disabled = !0, d.support.optDisabled = !h.disabled; var j = null; d.support.scriptEval = function () { if (j === null) { var b = c.documentElement, e = c.createElement("script"), f = "script" + d.now(); try { e.appendChild(c.createTextNode("window." + f + "=1;")) } catch (g) { } b.insertBefore(e, b.firstChild), a[f] ? (j = !0, delete a[f]) : j = !1, b.removeChild(e) } return j }; try { delete b.test } catch (k) { d.support.deleteExpando = !1 } !b.addEventListener && b.attachEvent && b.fireEvent && (b.attachEvent("onclick", function l() { d.support.noCloneEvent = !1, b.detachEvent("onclick", l) }), b.cloneNode(!0).fireEvent("onclick")), b = c.createElement("div"), b.innerHTML = "<input type='radio' name='radiotest' checked='checked'/>"; var m = c.createDocumentFragment(); m.appendChild(b.firstChild), d.support.checkClone = m.cloneNode(!0).cloneNode(!0).lastChild.checked, d(function () { var a = c.createElement("div"), b = c.getElementsByTagName("body")[0]; if (b) { a.style.width = a.style.paddingLeft = "1px", b.appendChild(a), d.boxModel = d.support.boxModel = a.offsetWidth === 2, "zoom" in a.style && (a.style.display = "inline", a.style.zoom = 1, d.support.inlineBlockNeedsLayout = a.offsetWidth === 2, a.style.display = "", a.innerHTML = "<div style='width:4px;'></div>", d.support.shrinkWrapBlocks = a.offsetWidth !== 2), a.innerHTML = "<table><tr><td style='padding:0;border:0;display:none'></td><td>t</td></tr></table>"; var e = a.getElementsByTagName("td"); d.support.reliableHiddenOffsets = e[0].offsetHeight === 0, e[0].style.display = "", e[1].style.display = "none", d.support.reliableHiddenOffsets = d.support.reliableHiddenOffsets && e[0].offsetHeight === 0, a.innerHTML = "", c.defaultView && c.defaultView.getComputedStyle && (a.style.width = "1px", a.style.marginRight = "0", d.support.reliableMarginRight = (parseInt(c.defaultView.getComputedStyle(a, null).marginRight, 10) || 0) === 0), b.removeChild(a).style.display = "none", a = e = null } }); var n = function (a) { var b = c.createElement("div"); a = "on" + a; if (!b.attachEvent) return !0; var d = a in b; d || (b.setAttribute(a, "return;"), d = typeof b[a] === "function"); return d }; d.support.submitBubbles = n("submit"), d.support.changeBubbles = n("change"), b = e = f = null } }(); var g = /^(?:\{.*\}|\[.*\])$/; d.extend({ cache: {}, uuid: 0, expando: "jQuery" + (d.fn.jquery + Math.random()).replace(/\D/g, ""), noData: { embed: !0, object: "clsid:D27CDB6E-AE6D-11cf-96B8-444553540000", applet: !0 }, hasData: function (a) { a = a.nodeType ? d.cache[a[d.expando]] : a[d.expando]; return !!a && !i(a) }, data: function (a, c, e, f) { if (d.acceptData(a)) { var g = d.expando, h = typeof c === "string", i, j = a.nodeType, k = j ? d.cache : a, l = j ? a[d.expando] : a[d.expando] && d.expando; if ((!l || f && l && !k[l][g]) && h && e === b) return; l || (j ? a[d.expando] = l = ++d.uuid : l = d.expando), k[l] || (k[l] = {}, j || (k[l].toJSON = d.noop)); if (typeof c === "object" || typeof c === "function") f ? k[l][g] = d.extend(k[l][g], c) : k[l] = d.extend(k[l], c); i = k[l], f && (i[g] || (i[g] = {}), i = i[g]), e !== b && (i[c] = e); if (c === "events" && !i[c]) return i[g] && i[g].events; return h ? i[c] : i } }, removeData: function (b, c, e) { if (d.acceptData(b)) { var f = d.expando, g = b.nodeType, h = g ? d.cache : b, j = g ? b[d.expando] : d.expando; if (!h[j]) return; if (c) { var k = e ? h[j][f] : h[j]; if (k) { delete k[c]; if (!i(k)) return } } if (e) { delete h[j][f]; if (!i(h[j])) return } var l = h[j][f]; d.support.deleteExpando || h != a ? delete h[j] : h[j] = null, l ? (h[j] = {}, g || (h[j].toJSON = d.noop), h[j][f] = l) : g && (d.support.deleteExpando ? delete b[d.expando] : b.removeAttribute ? b.removeAttribute(d.expando) : b[d.expando] = null) } }, _data: function (a, b, c) { return d.data(a, b, c, !0) }, acceptData: function (a) { if (a.nodeName) { var b = d.noData[a.nodeName.toLowerCase()]; if (b) return b !== !0 && a.getAttribute("classid") === b } return !0 } }), d.fn.extend({ data: function (a, c) { var e = null; if (typeof a === "undefined") { if (this.length) { e = d.data(this[0]); if (this[0].nodeType === 1) { var f = this[0].attributes, g; for (var i = 0, j = f.length; i < j; i++) g = f[i].name, g.indexOf("data-") === 0 && (g = g.substr(5), h(this[0], g, e[g])) } } return e } if (typeof a === "object") return this.each(function () { d.data(this, a) }); var k = a.split("."); k[1] = k[1] ? "." + k[1] : ""; if (c === b) { e = this.triggerHandler("getData" + k[1] + "!", [k[0]]), e === b && this.length && (e = d.data(this[0], a), e = h(this[0], a, e)); return e === b && k[1] ? this.data(k[0]) : e } return this.each(function () { var b = d(this), e = [k[0], c]; b.triggerHandler("setData" + k[1] + "!", e), d.data(this, a, c), b.triggerHandler("changeData" + k[1] + "!", e) }) }, removeData: function (a) { return this.each(function () { d.removeData(this, a) }) } }), d.extend({ queue: function (a, b, c) { if (a) { b = (b || "fx") + "queue"; var e = d._data(a, b); if (!c) return e || []; !e || d.isArray(c) ? e = d._data(a, b, d.makeArray(c)) : e.push(c); return e } }, dequeue: function (a, b) { b = b || "fx"; var c = d.queue(a, b), e = c.shift(); e === "inprogress" && (e = c.shift()), e && (b === "fx" && c.unshift("inprogress"), e.call(a, function () { d.dequeue(a, b) })), c.length || d.removeData(a, b + "queue", !0) } }), d.fn.extend({ queue: function (a, c) { typeof a !== "string" && (c = a, a = "fx"); if (c === b) return d.queue(this[0], a); return this.each(function (b) { var e = d.queue(this, a, c); a === "fx" && e[0] !== "inprogress" && d.dequeue(this, a) }) }, dequeue: function (a) { return this.each(function () { d.dequeue(this, a) }) }, delay: function (a, b) { a = d.fx ? d.fx.speeds[a] || a : a, b = b || "fx"; return this.queue(b, function () { var c = this; setTimeout(function () { d.dequeue(c, b) }, a) }) }, clearQueue: function (a) { return this.queue(a || "fx", []) } }); var j = /[\n\t\r]/g, k = /\s+/, l = /\r/g, m = /^(?:href|src|style)$/, n = /^(?:button|input)$/i, o = /^(?:button|input|object|select|textarea)$/i, p = /^a(?:rea)?$/i, q = /^(?:radio|checkbox)$/i; d.props = { "for": "htmlFor", "class": "className", readonly: "readOnly", maxlength: "maxLength", cellspacing: "cellSpacing", rowspan: "rowSpan", colspan: "colSpan", tabindex: "tabIndex", usemap: "useMap", frameborder: "frameBorder" }, d.fn.extend({ attr: function (a, b) { return d.access(this, a, b, !0, d.attr) }, removeAttr: function (a, b) { return this.each(function () { d.attr(this, a, ""), this.nodeType === 1 && this.removeAttribute(a) }) }, addClass: function (a) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c.addClass(a.call(this, b, c.attr("class"))) }); if (a && typeof a === "string") { var b = (a || "").split(k); for (var c = 0, e = this.length; c < e; c++) { var f = this[c]; if (f.nodeType === 1) if (f.className) { var g = " " + f.className + " ", h = f.className; for (var i = 0, j = b.length; i < j; i++) g.indexOf(" " + b[i] + " ") < 0 && (h += " " + b[i]); f.className = d.trim(h) } else f.className = a } } return this }, removeClass: function (a) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c.removeClass(a.call(this, b, c.attr("class"))) }); if (a && typeof a === "string" || a === b) { var c = (a || "").split(k); for (var e = 0, f = this.length; e < f; e++) { var g = this[e]; if (g.nodeType === 1 && g.className) if (a) { var h = (" " + g.className + " ").replace(j, " "); for (var i = 0, l = c.length; i < l; i++) h = h.replace(" " + c[i] + " ", " "); g.className = d.trim(h) } else g.className = "" } } return this }, toggleClass: function (a, b) { var c = typeof a, e = typeof b === "boolean"; if (d.isFunction(a)) return this.each(function (c) { var e = d(this); e.toggleClass(a.call(this, c, e.attr("class"), b), b) }); return this.each(function () { if (c === "string") { var f, g = 0, h = d(this), i = b, j = a.split(k); while (f = j[g++]) i = e ? i : !h.hasClass(f), h[i ? "addClass" : "removeClass"](f) } else if (c === "undefined" || c === "boolean") this.className && d._data(this, "__className__", this.className), this.className = this.className || a === !1 ? "" : d._data(this, "__className__") || "" }) }, hasClass: function (a) { var b = " " + a + " "; for (var c = 0, d = this.length; c < d; c++) if ((" " + this[c].className + " ").replace(j, " ").indexOf(b) > -1) return !0; return !1 }, val: function (a) { if (!arguments.length) { var c = this[0]; if (c) { if (d.nodeName(c, "option")) { var e = c.attributes.value; return !e || e.specified ? c.value : c.text } if (d.nodeName(c, "select")) { var f = c.selectedIndex, g = [], h = c.options, i = c.type === "select-one"; if (f < 0) return null; for (var j = i ? f : 0, k = i ? f + 1 : h.length; j < k; j++) { var m = h[j]; if (m.selected && (d.support.optDisabled ? !m.disabled : m.getAttribute("disabled") === null) && (!m.parentNode.disabled || !d.nodeName(m.parentNode, "optgroup"))) { a = d(m).val(); if (i) return a; g.push(a) } } if (i && !g.length && h.length) return d(h[f]).val(); return g } if (q.test(c.type) && !d.support.checkOn) return c.getAttribute("value") === null ? "on" : c.value; return (c.value || "").replace(l, "") } return b } var n = d.isFunction(a); return this.each(function (b) { var c = d(this), e = a; if (this.nodeType === 1) { n && (e = a.call(this, b, c.val())), e == null ? e = "" : typeof e === "number" ? e += "" : d.isArray(e) && (e = d.map(e, function (a) { return a == null ? "" : a + "" })); if (d.isArray(e) && q.test(this.type)) this.checked = d.inArray(c.val(), e) >= 0; else if (d.nodeName(this, "select")) { var f = d.makeArray(e); d("option", this).each(function () { this.selected = d.inArray(d(this).val(), f) >= 0 }), f.length || (this.selectedIndex = -1) } else this.value = e } }) } }), d.extend({ attrFn: { val: !0, css: !0, html: !0, text: !0, data: !0, width: !0, height: !0, offset: !0 }, attr: function (a, c, e, f) { if (!a || a.nodeType === 3 || a.nodeType === 8 || a.nodeType === 2) return b; if (f && c in d.attrFn) return d(a)[c](e); var g = a.nodeType !== 1 || !d.isXMLDoc(a), h = e !== b; c = g && d.props[c] || c; if (a.nodeType === 1) { var i = m.test(c); if (c === "selected" && !d.support.optSelected) { var j = a.parentNode; j && (j.selectedIndex, j.parentNode && j.parentNode.selectedIndex) } if ((c in a || a[c] !== b) && g && !i) { h && (c === "type" && n.test(a.nodeName) && a.parentNode && d.error("type property can't be changed"), e === null ? a.nodeType === 1 && a.removeAttribute(c) : a[c] = e); if (d.nodeName(a, "form") && a.getAttributeNode(c)) return a.getAttributeNode(c).nodeValue; if (c === "tabIndex") { var k = a.getAttributeNode("tabIndex"); return k && k.specified ? k.value : o.test(a.nodeName) || p.test(a.nodeName) && a.href ? 0 : b } return a[c] } if (!d.support.style && g && c === "style") { h && (a.style.cssText = "" + e); return a.style.cssText } h && a.setAttribute(c, "" + e); if (!a.attributes[c] && (a.hasAttribute && !a.hasAttribute(c))) return b; var l = !d.support.hrefNormalized && g && i ? a.getAttribute(c, 2) : a.getAttribute(c); return l === null ? b : l } h && (a[c] = e); return a[c] } }); var r = /\.(.*)$/, s = /^(?:textarea|input|select)$/i, t = /\./g, u = / /g, v = /[^\w\s.|`]/g, w = function (a) { return a.replace(v, "\\$&") }; d.event = { add: function (c, e, f, g) { if (c.nodeType !== 3 && c.nodeType !== 8) { try { d.isWindow(c) && (c !== a && !c.frameElement) && (c = a) } catch (h) { } if (f === !1) f = x; else if (!f) return; var i, j; f.handler && (i = f, f = i.handler), f.guid || (f.guid = d.guid++); var k = d._data(c); if (!k) return; var l = k.events, m = k.handle; l || (k.events = l = {}), m || (k.handle = m = function (a) { return typeof d !== "undefined" && d.event.triggered !== a.type ? d.event.handle.apply(m.elem, arguments) : b }), m.elem = c, e = e.split(" "); var n, o = 0, p; while (n = e[o++]) { j = i ? d.extend({}, i) : { handler: f, data: g }, n.indexOf(".") > -1 ? (p = n.split("."), n = p.shift(), j.namespace = p.slice(0).sort().join(".")) : (p = [], j.namespace = ""), j.type = n, j.guid || (j.guid = f.guid); var q = l[n], r = d.event.special[n] || {}; if (!q) { q = l[n] = []; if (!r.setup || r.setup.call(c, g, p, m) === !1) c.addEventListener ? c.addEventListener(n, m, !1) : c.attachEvent && c.attachEvent("on" + n, m) } r.add && (r.add.call(c, j), j.handler.guid || (j.handler.guid = f.guid)), q.push(j), d.event.global[n] = !0 } c = null } }, global: {}, remove: function (a, c, e, f) { if (a.nodeType !== 3 && a.nodeType !== 8) { e === !1 && (e = x); var g, h, i, j, k = 0, l, m, n, o, p, q, r, s = d.hasData(a) && d._data(a), t = s && s.events; if (!s || !t) return; c && c.type && (e = c.handler, c = c.type); if (!c || typeof c === "string" && c.charAt(0) === ".") { c = c || ""; for (h in t) d.event.remove(a, h + c); return } c = c.split(" "); while (h = c[k++]) { r = h, q = null, l = h.indexOf(".") < 0, m = [], l || (m = h.split("."), h = m.shift(), n = new RegExp("(^|\\.)" + d.map(m.slice(0).sort(), w).join("\\.(?:.*\\.)?") + "(\\.|$)")), p = t[h]; if (!p) continue; if (!e) { for (j = 0; j < p.length; j++) { q = p[j]; if (l || n.test(q.namespace)) d.event.remove(a, r, q.handler, j), p.splice(j--, 1) } continue } o = d.event.special[h] || {}; for (j = f || 0; j < p.length; j++) { q = p[j]; if (e.guid === q.guid) { if (l || n.test(q.namespace)) f == null && p.splice(j--, 1), o.remove && o.remove.call(a, q); if (f != null) break } } if (p.length === 0 || f != null && p.length === 1) (!o.teardown || o.teardown.call(a, m) === !1) && d.removeEvent(a, h, s.handle), g = null, delete t[h] } if (d.isEmptyObject(t)) { var u = s.handle; u && (u.elem = null), delete s.events, delete s.handle, d.isEmptyObject(s) && d.removeData(a, b, !0) } } }, trigger: function (a, c, e) { var f = a.type || a, g = arguments[3]; if (!g) { a = typeof a === "object" ? a[d.expando] ? a : d.extend(d.Event(f), a) : d.Event(f), f.indexOf("!") >= 0 && (a.type = f = f.slice(0, -1), a.exclusive = !0), e || (a.stopPropagation(), d.event.global[f] && d.each(d.cache, function () { var b = d.expando, e = this[b]; e && e.events && e.events[f] && d.event.trigger(a, c, e.handle.elem) })); if (!e || e.nodeType === 3 || e.nodeType === 8) return b; a.result = b, a.target = e, c = d.makeArray(c), c.unshift(a) } a.currentTarget = e; var h = d._data(e, "handle"); h && h.apply(e, c); var i = e.parentNode || e.ownerDocument; try { e && e.nodeName && d.noData[e.nodeName.toLowerCase()] || e["on" + f] && e["on" + f].apply(e, c) === !1 && (a.result = !1, a.preventDefault()) } catch (j) { } if (!a.isPropagationStopped() && i) d.event.trigger(a, c, i, !0); else if (!a.isDefaultPrevented()) { var k, l = a.target, m = f.replace(r, ""), n = d.nodeName(l, "a") && m === "click", o = d.event.special[m] || {}; if ((!o._default || o._default.call(e, a) === !1) && !n && !(l && l.nodeName && d.noData[l.nodeName.toLowerCase()])) { try { l[m] && (k = l["on" + m], k && (l["on" + m] = null), d.event.triggered = a.type, l[m]()) } catch (p) { } k && (l["on" + m] = k), d.event.triggered = b } } }, handle: function (c) { var e, f, g, h, i, j = [], k = d.makeArray(arguments); c = k[0] = d.event.fix(c || a.event), c.currentTarget = this, e = c.type.indexOf(".") < 0 && !c.exclusive, e || (g = c.type.split("."), c.type = g.shift(), j = g.slice(0).sort(), h = new RegExp("(^|\\.)" + j.join("\\.(?:.*\\.)?") + "(\\.|$)")), c.namespace = c.namespace || j.join("."), i = d._data(this, "events"), f = (i || {})[c.type]; if (i && f) { f = f.slice(0); for (var l = 0, m = f.length; l < m; l++) { var n = f[l]; if (e || h.test(n.namespace)) { c.handler = n.handler, c.data = n.data, c.handleObj = n; var o = n.handler.apply(this, k); o !== b && (c.result = o, o === !1 && (c.preventDefault(), c.stopPropagation())); if (c.isImmediatePropagationStopped()) break } } } return c.result }, props: "altKey attrChange attrName bubbles button cancelable charCode clientX clientY ctrlKey currentTarget data detail eventPhase fromElement handler keyCode layerX layerY metaKey newValue offsetX offsetY pageX pageY prevValue relatedNode relatedTarget screenX screenY shiftKey srcElement target toElement view wheelDelta which".split(" "), fix: function (a) { if (a[d.expando]) return a; var e = a; a = d.Event(e); for (var f = this.props.length, g; f;) g = this.props[--f], a[g] = e[g]; a.target || (a.target = a.srcElement || c), a.target.nodeType === 3 && (a.target = a.target.parentNode), !a.relatedTarget && a.fromElement && (a.relatedTarget = a.fromElement === a.target ? a.toElement : a.fromElement); if (a.pageX == null && a.clientX != null) { var h = c.documentElement, i = c.body; a.pageX = a.clientX + (h && h.scrollLeft || i && i.scrollLeft || 0) - (h && h.clientLeft || i && i.clientLeft || 0), a.pageY = a.clientY + (h && h.scrollTop || i && i.scrollTop || 0) - (h && h.clientTop || i && i.clientTop || 0) } a.which == null && (a.charCode != null || a.keyCode != null) && (a.which = a.charCode != null ? a.charCode : a.keyCode), !a.metaKey && a.ctrlKey && (a.metaKey = a.ctrlKey), !a.which && a.button !== b && (a.which = a.button & 1 ? 1 : a.button & 2 ? 3 : a.button & 4 ? 2 : 0); return a }, guid: 1e8, proxy: d.proxy, special: { ready: { setup: d.bindReady, teardown: d.noop }, live: { add: function (a) { d.event.add(this, H(a.origType, a.selector), d.extend({}, a, { handler: G, guid: a.handler.guid })) }, remove: function (a) { d.event.remove(this, H(a.origType, a.selector), a) } }, beforeunload: { setup: function (a, b, c) { d.isWindow(this) && (this.onbeforeunload = c) }, teardown: function (a, b) { this.onbeforeunload === b && (this.onbeforeunload = null) } } } }, d.removeEvent = c.removeEventListener ? function (a, b, c) { a.removeEventListener && a.removeEventListener(b, c, !1) } : function (a, b, c) { a.detachEvent && a.detachEvent("on" + b, c) }, d.Event = function (a) { if (!this.preventDefault) return new d.Event(a); a && a.type ? (this.originalEvent = a, this.type = a.type, this.isDefaultPrevented = a.defaultPrevented || a.returnValue === !1 || a.getPreventDefault && a.getPreventDefault() ? y : x) : this.type = a, this.timeStamp = d.now(), this[d.expando] = !0 }, d.Event.prototype = { preventDefault: function () { this.isDefaultPrevented = y; var a = this.originalEvent; a && (a.preventDefault ? a.preventDefault() : a.returnValue = !1) }, stopPropagation: function () { this.isPropagationStopped = y; var a = this.originalEvent; a && (a.stopPropagation && a.stopPropagation(), a.cancelBubble = !0) }, stopImmediatePropagation: function () { this.isImmediatePropagationStopped = y, this.stopPropagation() }, isDefaultPrevented: x, isPropagationStopped: x, isImmediatePropagationStopped: x }; var z = function (a) { var b = a.relatedTarget; try { if (b && b !== c && !b.parentNode) return; while (b && b !== this) b = b.parentNode; b !== this && (a.type = a.data, d.event.handle.apply(this, arguments)) } catch (e) { } }, A = function (a) { a.type = a.data, d.event.handle.apply(this, arguments) }; d.each({ mouseenter: "mouseover", mouseleave: "mouseout" }, function (a, b) { d.event.special[a] = { setup: function (c) { d.event.add(this, b, c && c.selector ? A : z, a) }, teardown: function (a) { d.event.remove(this, b, a && a.selector ? A : z) } } }), d.support.submitBubbles || (d.event.special.submit = { setup: function (a, b) { if (this.nodeName && this.nodeName.toLowerCase() !== "form") d.event.add(this, "click.specialSubmit", function (a) { var b = a.target, c = b.type; (c === "submit" || c === "image") && d(b).closest("form").length && E("submit", this, arguments) }), d.event.add(this, "keypress.specialSubmit", function (a) { var b = a.target, c = b.type; (c === "text" || c === "password") && d(b).closest("form").length && a.keyCode === 13 && E("submit", this, arguments) }); else return !1 }, teardown: function (a) { d.event.remove(this, ".specialSubmit") } }); if (!d.support.changeBubbles) { var B, C = function (a) { var b = a.type, c = a.value; b === "radio" || b === "checkbox" ? c = a.checked : b === "select-multiple" ? c = a.selectedIndex > -1 ? d.map(a.options, function (a) { return a.selected }).join("-") : "" : a.nodeName.toLowerCase() === "select" && (c = a.selectedIndex); return c }, D = function D(a) { var c = a.target, e, f; if (s.test(c.nodeName) && !c.readOnly) { e = d._data(c, "_change_data"), f = C(c), (a.type !== "focusout" || c.type !== "radio") && d._data(c, "_change_data", f); if (e === b || f === e) return; if (e != null || f) a.type = "change", a.liveFired = b, d.event.trigger(a, arguments[1], c) } }; d.event.special.change = { filters: { focusout: D, beforedeactivate: D, click: function (a) { var b = a.target, c = b.type; (c === "radio" || c === "checkbox" || b.nodeName.toLowerCase() === "select") && D.call(this, a) }, keydown: function (a) { var b = a.target, c = b.type; (a.keyCode === 13 && b.nodeName.toLowerCase() !== "textarea" || a.keyCode === 32 && (c === "checkbox" || c === "radio") || c === "select-multiple") && D.call(this, a) }, beforeactivate: function (a) { var b = a.target; d._data(b, "_change_data", C(b)) } }, setup: function (a, b) { if (this.type === "file") return !1; for (var c in B) d.event.add(this, c + ".specialChange", B[c]); return s.test(this.nodeName) }, teardown: function (a) { d.event.remove(this, ".specialChange"); return s.test(this.nodeName) } }, B = d.event.special.change.filters, B.focus = B.beforeactivate } c.addEventListener && d.each({ focus: "focusin", blur: "focusout" }, function (a, b) { function f(a) { var c = d.event.fix(a); c.type = b, c.originalEvent = {}, d.event.trigger(c, null, c.target), c.isDefaultPrevented() && a.preventDefault() } var e = 0; d.event.special[b] = { setup: function () { e++ === 0 && c.addEventListener(a, f, !0) }, teardown: function () { --e === 0 && c.removeEventListener(a, f, !0) } } }), d.each(["bind", "one"], function (a, c) { d.fn[c] = function (a, e, f) { if (typeof a === "object") { for (var g in a) this[c](g, e, a[g], f); return this } if (d.isFunction(e) || e === !1) f = e, e = b; var h = c === "one" ? d.proxy(f, function (a) { d(this).unbind(a, h); return f.apply(this, arguments) }) : f; if (a === "unload" && c !== "one") this.one(a, e, f); else for (var i = 0, j = this.length; i < j; i++) d.event.add(this[i], a, h, e); return this } }), d.fn.extend({ unbind: function (a, b) { if (typeof a !== "object" || a.preventDefault) for (var e = 0, f = this.length; e < f; e++) d.event.remove(this[e], a, b); else for (var c in a) this.unbind(c, a[c]); return this }, delegate: function (a, b, c, d) { return this.live(b, c, d, a) }, undelegate: function (a, b, c) { return arguments.length === 0 ? this.unbind("live") : this.die(b, null, c, a) }, trigger: function (a, b) { return this.each(function () { d.event.trigger(a, b, this) }) }, triggerHandler: function (a, b) { if (this[0]) { var c = d.Event(a); c.preventDefault(), c.stopPropagation(), d.event.trigger(c, b, this[0]); return c.result } }, toggle: function (a) { var b = arguments, c = 1; while (c < b.length) d.proxy(a, b[c++]); return this.click(d.proxy(a, function (e) { var f = (d._data(this, "lastToggle" + a.guid) || 0) % c; d._data(this, "lastToggle" + a.guid, f + 1), e.preventDefault(); return b[f].apply(this, arguments) || !1 })) }, hover: function (a, b) { return this.mouseenter(a).mouseleave(b || a) } }); var F = { focus: "focusin", blur: "focusout", mouseenter: "mouseover", mouseleave: "mouseout" }; d.each(["live", "die"], function (a, c) { d.fn[c] = function (a, e, f, g) { var h, i = 0, j, k, l, m = g || this.selector, n = g ? this : d(this.context); if (typeof a === "object" && !a.preventDefault) { for (var o in a) n[c](o, e, a[o], m); return this } d.isFunction(e) && (f = e, e = b), a = (a || "").split(" "); while ((h = a[i++]) != null) { j = r.exec(h), k = "", j && (k = j[0], h = h.replace(r, "")); if (h === "hover") { a.push("mouseenter" + k, "mouseleave" + k); continue } l = h, h === "focus" || h === "blur" ? (a.push(F[h] + k), h = h + k) : h = (F[h] || h) + k; if (c === "live") for (var p = 0, q = n.length; p < q; p++) d.event.add(n[p], "live." + H(h, m), { data: e, selector: m, handler: f, origType: h, origHandler: f, preType: l }); else n.unbind("live." + H(h, m), f) } return this } }), d.each("blur focus focusin focusout load resize scroll unload click dblclick mousedown mouseup mousemove mouseover mouseout mouseenter mouseleave change select submit keydown keypress keyup error".split(" "), function (a, b) { d.fn[b] = function (a, c) { c == null && (c = a, a = null); return arguments.length > 0 ? this.bind(b, a, c) : this.trigger(b) }, d.attrFn && (d.attrFn[b] = !0) }), function () { function u(a, b, c, d, e, f) { for (var g = 0, h = d.length; g < h; g++) { var i = d[g]; if (i) { var j = !1; i = i[a]; while (i) { if (i.sizcache === c) { j = d[i.sizset]; break } if (i.nodeType === 1) { f || (i.sizcache = c, i.sizset = g); if (typeof b !== "string") { if (i === b) { j = !0; break } } else if (k.filter(b, [i]).length > 0) { j = i; break } } i = i[a] } d[g] = j } } } function t(a, b, c, d, e, f) { for (var g = 0, h = d.length; g < h; g++) { var i = d[g]; if (i) { var j = !1; i = i[a]; while (i) { if (i.sizcache === c) { j = d[i.sizset]; break } i.nodeType === 1 && !f && (i.sizcache = c, i.sizset = g); if (i.nodeName.toLowerCase() === b) { j = i; break } i = i[a] } d[g] = j } } } var a = /((?:\((?:\([^()]+\)|[^()]+)+\)|\[(?:\[[^\[\]]*\]|['"][^'"]*['"]|[^\[\]'"]+)+\]|\\.|[^ >+~,(\[\\]+)+|[>+~])(\s*,\s*)?((?:.|\r|\n)*)/g, e = 0, f = Object.prototype.toString, g = !1, h = !0, i = /\\/g, j = /\W/;[0, 0].sort(function () { h = !1; return 0 }); var k = function (b, d, e, g) { e = e || [], d = d || c; var h = d; if (d.nodeType !== 1 && d.nodeType !== 9) return []; if (!b || typeof b !== "string") return e; var i, j, n, o, q, r, s, t, u = !0, w = k.isXML(d), x = [], y = b; do { a.exec(""), i = a.exec(y); if (i) { y = i[3], x.push(i[1]); if (i[2]) { o = i[3]; break } } } while (i); if (x.length > 1 && m.exec(b)) if (x.length === 2 && l.relative[x[0]]) j = v(x[0] + x[1], d); else { j = l.relative[x[0]] ? [d] : k(x.shift(), d); while (x.length) b = x.shift(), l.relative[b] && (b += x.shift()), j = v(b, j) } else { !g && x.length > 1 && d.nodeType === 9 && !w && l.match.ID.test(x[0]) && !l.match.ID.test(x[x.length - 1]) && (q = k.find(x.shift(), d, w), d = q.expr ? k.filter(q.expr, q.set)[0] : q.set[0]); if (d) { q = g ? { expr: x.pop(), set: p(g) } : k.find(x.pop(), x.length === 1 && (x[0] === "~" || x[0] === "+") && d.parentNode ? d.parentNode : d, w), j = q.expr ? k.filter(q.expr, q.set) : q.set, x.length > 0 ? n = p(j) : u = !1; while (x.length) r = x.pop(), s = r, l.relative[r] ? s = x.pop() : r = "", s == null && (s = d), l.relative[r](n, s, w) } else n = x = [] } n || (n = j), n || k.error(r || b); if (f.call(n) === "[object Array]") if (u) if (d && d.nodeType === 1) for (t = 0; n[t] != null; t++) n[t] && (n[t] === !0 || n[t].nodeType === 1 && k.contains(d, n[t])) && e.push(j[t]); else for (t = 0; n[t] != null; t++) n[t] && n[t].nodeType === 1 && e.push(j[t]); else e.push.apply(e, n); else p(n, e); o && (k(o, h, e, g), k.uniqueSort(e)); return e }; k.uniqueSort = function (a) { if (r) { g = h, a.sort(r); if (g) for (var b = 1; b < a.length; b++) a[b] === a[b - 1] && a.splice(b--, 1) } return a }, k.matches = function (a, b) { return k(a, null, null, b) }, k.matchesSelector = function (a, b) { return k(b, null, null, [a]).length > 0 }, k.find = function (a, b, c) { var d; if (!a) return []; for (var e = 0, f = l.order.length; e < f; e++) { var g, h = l.order[e]; if (g = l.leftMatch[h].exec(a)) { var j = g[1]; g.splice(1, 1); if (j.substr(j.length - 1) !== "\\") { g[1] = (g[1] || "").replace(i, ""), d = l.find[h](g, b, c); if (d != null) { a = a.replace(l.match[h], ""); break } } } } d || (d = typeof b.getElementsByTagName !== "undefined" ? b.getElementsByTagName("*") : []); return { set: d, expr: a } }, k.filter = function (a, c, d, e) { var f, g, h = a, i = [], j = c, m = c && c[0] && k.isXML(c[0]); while (a && c.length) { for (var n in l.filter) if ((f = l.leftMatch[n].exec(a)) != null && f[2]) { var o, p, q = l.filter[n], r = f[1]; g = !1, f.splice(1, 1); if (r.substr(r.length - 1) === "\\") continue; j === i && (i = []); if (l.preFilter[n]) { f = l.preFilter[n](f, j, d, i, e, m); if (f) { if (f === !0) continue } else g = o = !0 } if (f) for (var s = 0; (p = j[s]) != null; s++) if (p) { o = q(p, f, s, j); var t = e ^ !!o; d && o != null ? t ? g = !0 : j[s] = !1 : t && (i.push(p), g = !0) } if (o !== b) { d || (j = i), a = a.replace(l.match[n], ""); if (!g) return []; break } } if (a === h) if (g == null) k.error(a); else break; h = a } return j }, k.error = function (a) { throw "Syntax error, unrecognized expression: " + a }; var l = k.selectors = { order: ["ID", "NAME", "TAG"], match: { ID: /#((?:[\w\u00c0-\uFFFF\-]|\\.)+)/, CLASS: /\.((?:[\w\u00c0-\uFFFF\-]|\\.)+)/, NAME: /\[name=['"]*((?:[\w\u00c0-\uFFFF\-]|\\.)+)['"]*\]/, ATTR: /\[\s*((?:[\w\u00c0-\uFFFF\-]|\\.)+)\s*(?:(\S?=)\s*(?:(['"])(.*?)\3|(#?(?:[\w\u00c0-\uFFFF\-]|\\.)*)|)|)\s*\]/, TAG: /^((?:[\w\u00c0-\uFFFF\*\-]|\\.)+)/, CHILD: /:(only|nth|last|first)-child(?:\(\s*(even|odd|(?:[+\-]?\d+|(?:[+\-]?\d*)?n\s*(?:[+\-]\s*\d+)?))\s*\))?/, POS: /:(nth|eq|gt|lt|first|last|even|odd)(?:\((\d*)\))?(?=[^\-]|$)/, PSEUDO: /:((?:[\w\u00c0-\uFFFF\-]|\\.)+)(?:\((['"]?)((?:\([^\)]+\)|[^\(\)]*)+)\2\))?/ }, leftMatch: {}, attrMap: { "class": "className", "for": "htmlFor" }, attrHandle: { href: function (a) { return a.getAttribute("href") }, type: function (a) { return a.getAttribute("type") } }, relative: { "+": function (a, b) { var c = typeof b === "string", d = c && !j.test(b), e = c && !d; d && (b = b.toLowerCase()); for (var f = 0, g = a.length, h; f < g; f++) if (h = a[f]) { while ((h = h.previousSibling) && h.nodeType !== 1) { } a[f] = e || h && h.nodeName.toLowerCase() === b ? h || !1 : h === b } e && k.filter(b, a, !0) }, ">": function (a, b) { var c, d = typeof b === "string", e = 0, f = a.length; if (d && !j.test(b)) { b = b.toLowerCase(); for (; e < f; e++) { c = a[e]; if (c) { var g = c.parentNode; a[e] = g.nodeName.toLowerCase() === b ? g : !1 } } } else { for (; e < f; e++) c = a[e], c && (a[e] = d ? c.parentNode : c.parentNode === b); d && k.filter(b, a, !0) } }, "": function (a, b, c) { var d, f = e++, g = u; typeof b === "string" && !j.test(b) && (b = b.toLowerCase(), d = b, g = t), g("parentNode", b, f, a, d, c) }, "~": function (a, b, c) { var d, f = e++, g = u; typeof b === "string" && !j.test(b) && (b = b.toLowerCase(), d = b, g = t), g("previousSibling", b, f, a, d, c) } }, find: { ID: function (a, b, c) { if (typeof b.getElementById !== "undefined" && !c) { var d = b.getElementById(a[1]); return d && d.parentNode ? [d] : [] } }, NAME: function (a, b) { if (typeof b.getElementsByName !== "undefined") { var c = [], d = b.getElementsByName(a[1]); for (var e = 0, f = d.length; e < f; e++) d[e].getAttribute("name") === a[1] && c.push(d[e]); return c.length === 0 ? null : c } }, TAG: function (a, b) { if (typeof b.getElementsByTagName !== "undefined") return b.getElementsByTagName(a[1]) } }, preFilter: { CLASS: function (a, b, c, d, e, f) { a = " " + a[1].replace(i, "") + " "; if (f) return a; for (var g = 0, h; (h = b[g]) != null; g++) h && (e ^ (h.className && (" " + h.className + " ").replace(/[\t\n\r]/g, " ").indexOf(a) >= 0) ? c || d.push(h) : c && (b[g] = !1)); return !1 }, ID: function (a) { return a[1].replace(i, "") }, TAG: function (a, b) { return a[1].replace(i, "").toLowerCase() }, CHILD: function (a) { if (a[1] === "nth") { a[2] || k.error(a[0]), a[2] = a[2].replace(/^\+|\s*/g, ""); var b = /(-?)(\d*)(?:n([+\-]?\d*))?/.exec(a[2] === "even" && "2n" || a[2] === "odd" && "2n+1" || !/\D/.test(a[2]) && "0n+" + a[2] || a[2]); a[2] = b[1] + (b[2] || 1) - 0, a[3] = b[3] - 0 } else a[2] && k.error(a[0]); a[0] = e++; return a }, ATTR: function (a, b, c, d, e, f) { var g = a[1] = a[1].replace(i, ""); !f && l.attrMap[g] && (a[1] = l.attrMap[g]), a[4] = (a[4] || a[5] || "").replace(i, ""), a[2] === "~=" && (a[4] = " " + a[4] + " "); return a }, PSEUDO: function (b, c, d, e, f) { if (b[1] === "not") if ((a.exec(b[3]) || "").length > 1 || /^\w/.test(b[3])) b[3] = k(b[3], null, null, c); else { var g = k.filter(b[3], c, d, !0 ^ f); d || e.push.apply(e, g); return !1 } else if (l.match.POS.test(b[0]) || l.match.CHILD.test(b[0])) return !0; return b }, POS: function (a) { a.unshift(!0); return a } }, filters: { enabled: function (a) { return a.disabled === !1 && a.type !== "hidden" }, disabled: function (a) { return a.disabled === !0 }, checked: function (a) { return a.checked === !0 }, selected: function (a) { a.parentNode && a.parentNode.selectedIndex; return a.selected === !0 }, parent: function (a) { return !!a.firstChild }, empty: function (a) { return !a.firstChild }, has: function (a, b, c) { return !!k(c[3], a).length }, header: function (a) { return /h\d/i.test(a.nodeName) }, text: function (a) { var b = a.getAttribute("type"), c = a.type; return "text" === c && (b === c || b === null) }, radio: function (a) { return "radio" === a.type }, checkbox: function (a) { return "checkbox" === a.type }, file: function (a) { return "file" === a.type }, password: function (a) { return "password" === a.type }, submit: function (a) { return "submit" === a.type }, image: function (a) { return "image" === a.type }, reset: function (a) { return "reset" === a.type }, button: function (a) { return "button" === a.type || a.nodeName.toLowerCase() === "button" }, input: function (a) { return /input|select|textarea|button/i.test(a.nodeName) } }, setFilters: { first: function (a, b) { return b === 0 }, last: function (a, b, c, d) { return b === d.length - 1 }, even: function (a, b) { return b % 2 === 0 }, odd: function (a, b) { return b % 2 === 1 }, lt: function (a, b, c) { return b < c[3] - 0 }, gt: function (a, b, c) { return b > c[3] - 0 }, nth: function (a, b, c) { return c[3] - 0 === b }, eq: function (a, b, c) { return c[3] - 0 === b } }, filter: { PSEUDO: function (a, b, c, d) { var e = b[1], f = l.filters[e]; if (f) return f(a, c, b, d); if (e === "contains") return (a.textContent || a.innerText || k.getText([a]) || "").indexOf(b[3]) >= 0; if (e === "not") { var g = b[3]; for (var h = 0, i = g.length; h < i; h++) if (g[h] === a) return !1; return !0 } k.error(e) }, CHILD: function (a, b) { var c = b[1], d = a; switch (c) { case "only": case "first": while (d = d.previousSibling) if (d.nodeType === 1) return !1; if (c === "first") return !0; d = a; case "last": while (d = d.nextSibling) if (d.nodeType === 1) return !1; return !0; case "nth": var e = b[2], f = b[3]; if (e === 1 && f === 0) return !0; var g = b[0], h = a.parentNode; if (h && (h.sizcache !== g || !a.nodeIndex)) { var i = 0; for (d = h.firstChild; d; d = d.nextSibling) d.nodeType === 1 && (d.nodeIndex = ++i); h.sizcache = g } var j = a.nodeIndex - f; return e === 0 ? j === 0 : j % e === 0 && j / e >= 0 } }, ID: function (a, b) { return a.nodeType === 1 && a.getAttribute("id") === b }, TAG: function (a, b) { return b === "*" && a.nodeType === 1 || a.nodeName.toLowerCase() === b }, CLASS: function (a, b) { return (" " + (a.className || a.getAttribute("class")) + " ").indexOf(b) > -1 }, ATTR: function (a, b) { var c = b[1], d = l.attrHandle[c] ? l.attrHandle[c](a) : a[c] != null ? a[c] : a.getAttribute(c), e = d + "", f = b[2], g = b[4]; return d == null ? f === "!=" : f === "=" ? e === g : f === "*=" ? e.indexOf(g) >= 0 : f === "~=" ? (" " + e + " ").indexOf(g) >= 0 : g ? f === "!=" ? e !== g : f === "^=" ? e.indexOf(g) === 0 : f === "$=" ? e.substr(e.length - g.length) === g : f === "|=" ? e === g || e.substr(0, g.length + 1) === g + "-" : !1 : e && d !== !1 }, POS: function (a, b, c, d) { var e = b[2], f = l.setFilters[e]; if (f) return f(a, c, b, d) } } }, m = l.match.POS, n = function (a, b) { return "\\" + (b - 0 + 1) }; for (var o in l.match) l.match[o] = new RegExp(l.match[o].source + /(?![^\[]*\])(?![^\(]*\))/.source), l.leftMatch[o] = new RegExp(/(^(?:.|\r|\n)*?)/.source + l.match[o].source.replace(/\\(\d+)/g, n)); var p = function (a, b) { a = Array.prototype.slice.call(a, 0); if (b) { b.push.apply(b, a); return b } return a }; try { Array.prototype.slice.call(c.documentElement.childNodes, 0)[0].nodeType } catch (q) { p = function (a, b) { var c = 0, d = b || []; if (f.call(a) === "[object Array]") Array.prototype.push.apply(d, a); else if (typeof a.length === "number") for (var e = a.length; c < e; c++) d.push(a[c]); else for (; a[c]; c++) d.push(a[c]); return d } } var r, s; c.documentElement.compareDocumentPosition ? r = function (a, b) { if (a === b) { g = !0; return 0 } if (!a.compareDocumentPosition || !b.compareDocumentPosition) return a.compareDocumentPosition ? -1 : 1; return a.compareDocumentPosition(b) & 4 ? -1 : 1 } : (r = function (a, b) { var c, d, e = [], f = [], h = a.parentNode, i = b.parentNode, j = h; if (a === b) { g = !0; return 0 } if (h === i) return s(a, b); if (!h) return -1; if (!i) return 1; while (j) e.unshift(j), j = j.parentNode; j = i; while (j) f.unshift(j), j = j.parentNode; c = e.length, d = f.length; for (var k = 0; k < c && k < d; k++) if (e[k] !== f[k]) return s(e[k], f[k]); return k === c ? s(a, f[k], -1) : s(e[k], b, 1) }, s = function (a, b, c) { if (a === b) return c; var d = a.nextSibling; while (d) { if (d === b) return -1; d = d.nextSibling } return 1 }), k.getText = function (a) { var b = "", c; for (var d = 0; a[d]; d++) c = a[d], c.nodeType === 3 || c.nodeType === 4 ? b += c.nodeValue : c.nodeType !== 8 && (b += k.getText(c.childNodes)); return b }, function () { var a = c.createElement("div"), d = "script" + (new Date).getTime(), e = c.documentElement; a.innerHTML = "<a name='" + d + "'/>", e.insertBefore(a, e.firstChild), c.getElementById(d) && (l.find.ID = function (a, c, d) { if (typeof c.getElementById !== "undefined" && !d) { var e = c.getElementById(a[1]); return e ? e.id === a[1] || typeof e.getAttributeNode !== "undefined" && e.getAttributeNode("id").nodeValue === a[1] ? [e] : b : [] } }, l.filter.ID = function (a, b) { var c = typeof a.getAttributeNode !== "undefined" && a.getAttributeNode("id"); return a.nodeType === 1 && c && c.nodeValue === b }), e.removeChild(a), e = a = null }(), function () { var a = c.createElement("div"); a.appendChild(c.createComment("")), a.getElementsByTagName("*").length > 0 && (l.find.TAG = function (a, b) { var c = b.getElementsByTagName(a[1]); if (a[1] === "*") { var d = []; for (var e = 0; c[e]; e++) c[e].nodeType === 1 && d.push(c[e]); c = d } return c }), a.innerHTML = "<a href='#'></a>", a.firstChild && typeof a.firstChild.getAttribute !== "undefined" && a.firstChild.getAttribute("href") !== "#" && (l.attrHandle.href = function (a) { return a.getAttribute("href", 2) }), a = null }(), c.querySelectorAll && function () { var a = k, b = c.createElement("div"), d = "__sizzle__"; b.innerHTML = "<p class='TEST'></p>"; if (!b.querySelectorAll || b.querySelectorAll(".TEST").length !== 0) { k = function (b, e, f, g) { e = e || c; if (!g && !k.isXML(e)) { var h = /^(\w+$)|^\.([\w\-]+$)|^#([\w\-]+$)/.exec(b); if (h && (e.nodeType === 1 || e.nodeType === 9)) { if (h[1]) return p(e.getElementsByTagName(b), f); if (h[2] && l.find.CLASS && e.getElementsByClassName) return p(e.getElementsByClassName(h[2]), f) } if (e.nodeType === 9) { if (b === "body" && e.body) return p([e.body], f); if (h && h[3]) { var i = e.getElementById(h[3]); if (!i || !i.parentNode) return p([], f); if (i.id === h[3]) return p([i], f) } try { return p(e.querySelectorAll(b), f) } catch (j) { } } else if (e.nodeType === 1 && e.nodeName.toLowerCase() !== "object") { var m = e, n = e.getAttribute("id"), o = n || d, q = e.parentNode, r = /^\s*[+~]/.test(b); n ? o = o.replace(/'/g, "\\$&") : e.setAttribute("id", o), r && q && (e = e.parentNode); try { if (!r || q) return p(e.querySelectorAll("[id='" + o + "'] " + b), f) } catch (s) { } finally { n || m.removeAttribute("id") } } } return a(b, e, f, g) }; for (var e in a) k[e] = a[e]; b = null } }(), function () { var a = c.documentElement, b = a.matchesSelector || a.mozMatchesSelector || a.webkitMatchesSelector || a.msMatchesSelector; if (b) { var d = !b.call(c.createElement("div"), "div"), e = !1; try { b.call(c.documentElement, "[test!='']:sizzle") } catch (f) { e = !0 } k.matchesSelector = function (a, c) { c = c.replace(/\=\s*([^'"\]]*)\s*\]/g, "='$1']"); if (!k.isXML(a)) try { if (e || !l.match.PSEUDO.test(c) && !/!=/.test(c)) { var f = b.call(a, c); if (f || !d || a.document && a.document.nodeType !== 11) return f } } catch (g) { } return k(c, null, null, [a]).length > 0 } } }(), function () { var a = c.createElement("div"); a.innerHTML = "<div class='test e'></div><div class='test'></div>"; if (a.getElementsByClassName && a.getElementsByClassName("e").length !== 0) { a.lastChild.className = "e"; if (a.getElementsByClassName("e").length === 1) return; l.order.splice(1, 0, "CLASS"), l.find.CLASS = function (a, b, c) { if (typeof b.getElementsByClassName !== "undefined" && !c) return b.getElementsByClassName(a[1]) }, a = null } }(), c.documentElement.contains ? k.contains = function (a, b) { return a !== b && (a.contains ? a.contains(b) : !0) } : c.documentElement.compareDocumentPosition ? k.contains = function (a, b) { return !!(a.compareDocumentPosition(b) & 16) } : k.contains = function () { return !1 }, k.isXML = function (a) { var b = (a ? a.ownerDocument || a : 0).documentElement; return b ? b.nodeName !== "HTML" : !1 }; var v = function (a, b) { var c, d = [], e = "", f = b.nodeType ? [b] : b; while (c = l.match.PSEUDO.exec(a)) e += c[0], a = a.replace(l.match.PSEUDO, ""); a = l.relative[a] ? a + "*" : a; for (var g = 0, h = f.length; g < h; g++) k(a, f[g], d); return k.filter(e, d) }; d.find = k, d.expr = k.selectors, d.expr[":"] = d.expr.filters, d.unique = k.uniqueSort, d.text = k.getText, d.isXMLDoc = k.isXML, d.contains = k.contains }(); var I = /Until$/, J = /^(?:parents|prevUntil|prevAll)/, K = /,/, L = /^.[^:#\[\.,]*$/, M = Array.prototype.slice, N = d.expr.match.POS, O = { children: !0, contents: !0, next: !0, prev: !0 }; d.fn.extend({ find: function (a) { var b = this.pushStack("", "find", a), c = 0; for (var e = 0, f = this.length; e < f; e++) { c = b.length, d.find(a, this[e], b); if (e > 0) for (var g = c; g < b.length; g++) for (var h = 0; h < c; h++) if (b[h] === b[g]) { b.splice(g--, 1); break } } return b }, has: function (a) { var b = d(a); return this.filter(function () { for (var a = 0, c = b.length; a < c; a++) if (d.contains(this, b[a])) return !0 }) }, not: function (a) { return this.pushStack(Q(this, a, !1), "not", a) }, filter: function (a) { return this.pushStack(Q(this, a, !0), "filter", a) }, is: function (a) { return !!a && d.filter(a, this).length > 0 }, closest: function (a, b) { var c = [], e, f, g = this[0]; if (d.isArray(a)) { var h, i, j = {}, k = 1; if (g && a.length) { for (e = 0, f = a.length; e < f; e++) i = a[e], j[i] || (j[i] = d.expr.match.POS.test(i) ? d(i, b || this.context) : i); while (g && g.ownerDocument && g !== b) { for (i in j) h = j[i], (h.jquery ? h.index(g) > -1 : d(g).is(h)) && c.push({ selector: i, elem: g, level: k }); g = g.parentNode, k++ } } return c } var l = N.test(a) ? d(a, b || this.context) : null; for (e = 0, f = this.length; e < f; e++) { g = this[e]; while (g) { if (l ? l.index(g) > -1 : d.find.matchesSelector(g, a)) { c.push(g); break } g = g.parentNode; if (!g || !g.ownerDocument || g === b) break } } c = c.length > 1 ? d.unique(c) : c; return this.pushStack(c, "closest", a) }, index: function (a) { if (!a || typeof a === "string") return d.inArray(this[0], a ? d(a) : this.parent().children()); return d.inArray(a.jquery ? a[0] : a, this) }, add: function (a, b) { var c = typeof a === "string" ? d(a, b) : d.makeArray(a), e = d.merge(this.get(), c); return this.pushStack(P(c[0]) || P(e[0]) ? e : d.unique(e)) }, andSelf: function () { return this.add(this.prevObject) } }), d.each({ parent: function (a) { var b = a.parentNode; return b && b.nodeType !== 11 ? b : null }, parents: function (a) { return d.dir(a, "parentNode") }, parentsUntil: function (a, b, c) { return d.dir(a, "parentNode", c) }, next: function (a) { return d.nth(a, 2, "nextSibling") }, prev: function (a) { return d.nth(a, 2, "previousSibling") }, nextAll: function (a) { return d.dir(a, "nextSibling") }, prevAll: function (a) { return d.dir(a, "previousSibling") }, nextUntil: function (a, b, c) { return d.dir(a, "nextSibling", c) }, prevUntil: function (a, b, c) { return d.dir(a, "previousSibling", c) }, siblings: function (a) { return d.sibling(a.parentNode.firstChild, a) }, children: function (a) { return d.sibling(a.firstChild) }, contents: function (a) { return d.nodeName(a, "iframe") ? a.contentDocument || a.contentWindow.document : d.makeArray(a.childNodes) } }, function (a, b) { d.fn[a] = function (c, e) { var f = d.map(this, b, c), g = M.call(arguments); I.test(a) || (e = c), e && typeof e === "string" && (f = d.filter(e, f)), f = this.length > 1 && !O[a] ? d.unique(f) : f, (this.length > 1 || K.test(e)) && J.test(a) && (f = f.reverse()); return this.pushStack(f, a, g.join(",")) } }), d.extend({ filter: function (a, b, c) { c && (a = ":not(" + a + ")"); return b.length === 1 ? d.find.matchesSelector(b[0], a) ? [b[0]] : [] : d.find.matches(a, b) }, dir: function (a, c, e) { var f = [], g = a[c]; while (g && g.nodeType !== 9 && (e === b || g.nodeType !== 1 || !d(g).is(e))) g.nodeType === 1 && f.push(g), g = g[c]; return f }, nth: function (a, b, c, d) { b = b || 1; var e = 0; for (; a; a = a[c]) if (a.nodeType === 1 && ++e === b) break; return a }, sibling: function (a, b) { var c = []; for (; a; a = a.nextSibling) a.nodeType === 1 && a !== b && c.push(a); return c } }); var R = / jQuery\d+="(?:\d+|null)"/g, S = /^\s+/, T = /<(?!area|br|col|embed|hr|img|input|link|meta|param)(([\w:]+)[^>]*)\/>/ig, U = /<([\w:]+)/, V = /<tbody/i, W = /<|&#?\w+;/, X = /<(?:script|object|embed|option|style)/i, Y = /checked\s*(?:[^=]|=\s*.checked.)/i, Z = { option: [1, "<select multiple='multiple'>", "</select>"], legend: [1, "<fieldset>", "</fieldset>"], thead: [1, "<table>", "</table>"], tr: [2, "<table><tbody>", "</tbody></table>"], td: [3, "<table><tbody><tr>", "</tr></tbody></table>"], col: [2, "<table><tbody></tbody><colgroup>", "</colgroup></table>"], area: [1, "<map>", "</map>"], _default: [0, "", ""] }; Z.optgroup = Z.option, Z.tbody = Z.tfoot = Z.colgroup = Z.caption = Z.thead, Z.th = Z.td, d.support.htmlSerialize || (Z._default = [1, "div<div>", "</div>"]), d.fn.extend({ text: function (a) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c.text(a.call(this, b, c.text())) }); if (typeof a !== "object" && a !== b) return this.empty().append((this[0] && this[0].ownerDocument || c).createTextNode(a)); return d.text(this) }, wrapAll: function (a) { if (d.isFunction(a)) return this.each(function (b) { d(this).wrapAll(a.call(this, b)) }); if (this[0]) { var b = d(a, this[0].ownerDocument).eq(0).clone(!0); this[0].parentNode && b.insertBefore(this[0]), b.map(function () { var a = this; while (a.firstChild && a.firstChild.nodeType === 1) a = a.firstChild; return a }).append(this) } return this }, wrapInner: function (a) { if (d.isFunction(a)) return this.each(function (b) { d(this).wrapInner(a.call(this, b)) }); return this.each(function () { var b = d(this), c = b.contents(); c.length ? c.wrapAll(a) : b.append(a) }) }, wrap: function (a) { return this.each(function () { d(this).wrapAll(a) }) }, unwrap: function () { return this.parent().each(function () { d.nodeName(this, "body") || d(this).replaceWith(this.childNodes) }).end() }, append: function () { return this.domManip(arguments, !0, function (a) { this.nodeType === 1 && this.appendChild(a) }) }, prepend: function () { return this.domManip(arguments, !0, function (a) { this.nodeType === 1 && this.insertBefore(a, this.firstChild) }) }, before: function () { if (this[0] && this[0].parentNode) return this.domManip(arguments, !1, function (a) { this.parentNode.insertBefore(a, this) }); if (arguments.length) { var a = d(arguments[0]); a.push.apply(a, this.toArray()); return this.pushStack(a, "before", arguments) } }, after: function () { if (this[0] && this[0].parentNode) return this.domManip(arguments, !1, function (a) { this.parentNode.insertBefore(a, this.nextSibling) }); if (arguments.length) { var a = this.pushStack(this, "after", arguments); a.push.apply(a, d(arguments[0]).toArray()); return a } }, remove: function (a, b) { for (var c = 0, e; (e = this[c]) != null; c++) if (!a || d.filter(a, [e]).length) !b && e.nodeType === 1 && (d.cleanData(e.getElementsByTagName("*")), d.cleanData([e])), e.parentNode && e.parentNode.removeChild(e); return this }, empty: function () { for (var a = 0, b; (b = this[a]) != null; a++) { b.nodeType === 1 && d.cleanData(b.getElementsByTagName("*")); while (b.firstChild) b.removeChild(b.firstChild) } return this }, clone: function (a, b) { a = a == null ? !1 : a, b = b == null ? a : b; return this.map(function () { return d.clone(this, a, b) }) }, html: function (a) { if (a === b) return this[0] && this[0].nodeType === 1 ? this[0].innerHTML.replace(R, "") : null; if (typeof a !== "string" || X.test(a) || !d.support.leadingWhitespace && S.test(a) || Z[(U.exec(a) || ["", ""])[1].toLowerCase()]) d.isFunction(a) ? this.each(function (b) { var c = d(this); c.html(a.call(this, b, c.html())) }) : this.empty().append(a); else { a = a.replace(T, "<$1></$2>"); try { for (var c = 0, e = this.length; c < e; c++) this[c].nodeType === 1 && (d.cleanData(this[c].getElementsByTagName("*")), this[c].innerHTML = a) } catch (f) { this.empty().append(a) } } return this }, replaceWith: function (a) { if (this[0] && this[0].parentNode) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this), e = c.html(); c.replaceWith(a.call(this, b, e)) }); typeof a !== "string" && (a = d(a).detach()); return this.each(function () { var b = this.nextSibling, c = this.parentNode; d(this).remove(), b ? d(b).before(a) : d(c).append(a) }) } return this.length ? this.pushStack(d(d.isFunction(a) ? a() : a), "replaceWith", a) : this }, detach: function (a) { return this.remove(a, !0) }, domManip: function (a, c, e) { var f, g, h, i, j = a[0], k = []; if (!d.support.checkClone && arguments.length === 3 && typeof j === "string" && Y.test(j)) return this.each(function () { d(this).domManip(a, c, e, !0) }); if (d.isFunction(j)) return this.each(function (f) { var g = d(this); a[0] = j.call(this, f, c ? g.html() : b), g.domManip(a, c, e) }); if (this[0]) { i = j && j.parentNode, d.support.parentNode && i && i.nodeType === 11 && i.childNodes.length === this.length ? f = { fragment: i } : f = d.buildFragment(a, this, k), h = f.fragment, h.childNodes.length === 1 ? g = h = h.firstChild : g = h.firstChild; if (g) { c = c && d.nodeName(g, "tr"); for (var l = 0, m = this.length, n = m - 1; l < m; l++) e.call(c ? $(this[l], g) : this[l], f.cacheable || m > 1 && l < n ? d.clone(h, !0, !0) : h) } k.length && d.each(k, bc) } return this } }), d.buildFragment = function (a, b, e) { var f, g, h, i = b && b[0] ? b[0].ownerDocument || b[0] : c; a.length === 1 && typeof a[0] === "string" && a[0].length < 512 && i === c && a[0].charAt(0) === "<" && !X.test(a[0]) && (d.support.checkClone || !Y.test(a[0])) && (g = !0, h = d.fragments[a[0]], h && (h !== 1 && (f = h))), f || (f = i.createDocumentFragment(), d.clean(a, i, f, e)), g && (d.fragments[a[0]] = h ? f : 1); return { fragment: f, cacheable: g } }, d.fragments = {}, d.each({ appendTo: "append", prependTo: "prepend", insertBefore: "before", insertAfter: "after", replaceAll: "replaceWith" }, function (a, b) { d.fn[a] = function (c) { var e = [], f = d(c), g = this.length === 1 && this[0].parentNode; if (g && g.nodeType === 11 && g.childNodes.length === 1 && f.length === 1) { f[b](this[0]); return this } for (var h = 0, i = f.length; h < i; h++) { var j = (h > 0 ? this.clone(!0) : this).get(); d(f[h])[b](j), e = e.concat(j) } return this.pushStack(e, a, f.selector) } }), d.extend({ clone: function (a, b, c) { var e = a.cloneNode(!0), f, g, h; if ((!d.support.noCloneEvent || !d.support.noCloneChecked) && (a.nodeType === 1 || a.nodeType === 11) && !d.isXMLDoc(a)) { ba(a, e), f = bb(a), g = bb(e); for (h = 0; f[h]; ++h) ba(f[h], g[h]) } if (b) { _(a, e); if (c) { f = bb(a), g = bb(e); for (h = 0; f[h]; ++h) _(f[h], g[h]) } } return e }, clean: function (a, b, e, f) { b = b || c, typeof b.createElement === "undefined" && (b = b.ownerDocument || b[0] && b[0].ownerDocument || c); var g = []; for (var h = 0, i; (i = a[h]) != null; h++) { typeof i === "number" && (i += ""); if (!i) continue; if (typeof i !== "string" || W.test(i)) { if (typeof i === "string") { i = i.replace(T, "<$1></$2>"); var j = (U.exec(i) || ["", ""])[1].toLowerCase(), k = Z[j] || Z._default, l = k[0], m = b.createElement("div"); m.innerHTML = k[1] + i + k[2]; while (l--) m = m.lastChild; if (!d.support.tbody) { var n = V.test(i), o = j === "table" && !n ? m.firstChild && m.firstChild.childNodes : k[1] === "<table>" && !n ? m.childNodes : []; for (var p = o.length - 1; p >= 0; --p) d.nodeName(o[p], "tbody") && !o[p].childNodes.length && o[p].parentNode.removeChild(o[p]) } !d.support.leadingWhitespace && S.test(i) && m.insertBefore(b.createTextNode(S.exec(i)[0]), m.firstChild), i = m.childNodes } } else i = b.createTextNode(i); i.nodeType ? g.push(i) : g = d.merge(g, i) } if (e) for (h = 0; g[h]; h++) !f || !d.nodeName(g[h], "script") || g[h].type && g[h].type.toLowerCase() !== "text/javascript" ? (g[h].nodeType === 1 && g.splice.apply(g, [h + 1, 0].concat(d.makeArray(g[h].getElementsByTagName("script")))), e.appendChild(g[h])) : f.push(g[h].parentNode ? g[h].parentNode.removeChild(g[h]) : g[h]); return g }, cleanData: function (a) { var b, c, e = d.cache, f = d.expando, g = d.event.special, h = d.support.deleteExpando; for (var i = 0, j; (j = a[i]) != null; i++) { if (j.nodeName && d.noData[j.nodeName.toLowerCase()]) continue; c = j[d.expando]; if (c) { b = e[c] && e[c][f]; if (b && b.events) { for (var k in b.events) g[k] ? d.event.remove(j, k) : d.removeEvent(j, k, b.handle); b.handle && (b.handle.elem = null) } h ? delete j[d.expando] : j.removeAttribute && j.removeAttribute(d.expando), delete e[c] } } } }); var bd = /alpha\([^)]*\)/i, be = /opacity=([^)]*)/, bf = /-([a-z])/ig, bg = /([A-Z]|^ms)/g, bh = /^-?\d+(?:px)?$/i, bi = /^-?\d/, bj = { position: "absolute", visibility: "hidden", display: "block" }, bk = ["Left", "Right"], bl = ["Top", "Bottom"], bm, bn, bo, bp = function (a, b) { return b.toUpperCase() }; d.fn.css = function (a, c) { if (arguments.length === 2 && c === b) return this; return d.access(this, a, c, !0, function (a, c, e) { return e !== b ? d.style(a, c, e) : d.css(a, c) }) }, d.extend({ cssHooks: { opacity: { get: function (a, b) { if (b) { var c = bm(a, "opacity", "opacity"); return c === "" ? "1" : c } return a.style.opacity } } }, cssNumber: { zIndex: !0, fontWeight: !0, opacity: !0, zoom: !0, lineHeight: !0 }, cssProps: { "float": d.support.cssFloat ? "cssFloat" : "styleFloat" }, style: function (a, c, e, f) { if (a && a.nodeType !== 3 && a.nodeType !== 8 && a.style) { var g, h = d.camelCase(c), i = a.style, j = d.cssHooks[h]; c = d.cssProps[h] || h; if (e === b) { if (j && "get" in j && (g = j.get(a, !1, f)) !== b) return g; return i[c] } if (typeof e === "number" && isNaN(e) || e == null) return; typeof e === "number" && !d.cssNumber[h] && (e += "px"); if (!j || !("set" in j) || (e = j.set(a, e)) !== b) try { i[c] = e } catch (k) { } } }, css: function (a, c, e) { var f, g = d.camelCase(c), h = d.cssHooks[g]; c = d.cssProps[g] || g; if (h && "get" in h && (f = h.get(a, !0, e)) !== b) return f; if (bm) return bm(a, c, g) }, swap: function (a, b, c) { var d = {}; for (var e in b) d[e] = a.style[e], a.style[e] = b[e]; c.call(a); for (e in b) a.style[e] = d[e] }, camelCase: function (a) { return a.replace(bf, bp) } }), d.curCSS = d.css, d.each(["height", "width"], function (a, b) { d.cssHooks[b] = { get: function (a, c, e) { var f; if (c) { a.offsetWidth !== 0 ? f = bq(a, b, e) : d.swap(a, bj, function () { f = bq(a, b, e) }); if (f <= 0) { f = bm(a, b, b), f === "0px" && bo && (f = bo(a, b, b)); if (f != null) return f === "" || f === "auto" ? "0px" : f } if (f < 0 || f == null) { f = a.style[b]; return f === "" || f === "auto" ? "0px" : f } return typeof f === "string" ? f : f + "px" } }, set: function (a, b) { if (!bh.test(b)) return b; b = parseFloat(b); if (b >= 0) return b + "px" } } }), d.support.opacity || (d.cssHooks.opacity = { get: function (a, b) { return be.test((b && a.currentStyle ? a.currentStyle.filter : a.style.filter) || "") ? parseFloat(RegExp.$1) / 100 + "" : b ? "1" : "" }, set: function (a, b) { var c = a.style; c.zoom = 1; var e = d.isNaN(b) ? "" : "alpha(opacity=" + b * 100 + ")", f = c.filter || ""; c.filter = bd.test(f) ? f.replace(bd, e) : c.filter + " " + e } }), d(function () { d.support.reliableMarginRight || (d.cssHooks.marginRight = { get: function (a, b) { var c; d.swap(a, { display: "inline-block" }, function () { b ? c = bm(a, "margin-right", "marginRight") : c = a.style.marginRight }); return c } }) }), c.defaultView && c.defaultView.getComputedStyle && (bn = function (a, c, e) { var f, g, h; e = e.replace(bg, "-$1").toLowerCase(); if (!(g = a.ownerDocument.defaultView)) return b; if (h = g.getComputedStyle(a, null)) f = h.getPropertyValue(e), f === "" && !d.contains(a.ownerDocument.documentElement, a) && (f = d.style(a, e)); return f }), c.documentElement.currentStyle && (bo = function (a, b) { var c, d = a.currentStyle && a.currentStyle[b], e = a.runtimeStyle && a.runtimeStyle[b], f = a.style; !bh.test(d) && bi.test(d) && (c = f.left, e && (a.runtimeStyle.left = a.currentStyle.left), f.left = b === "fontSize" ? "1em" : d || 0, d = f.pixelLeft + "px", f.left = c, e && (a.runtimeStyle.left = e)); return d === "" ? "auto" : d }), bm = bn || bo, d.expr && d.expr.filters && (d.expr.filters.hidden = function (a) { var b = a.offsetWidth, c = a.offsetHeight; return b === 0 && c === 0 || !d.support.reliableHiddenOffsets && (a.style.display || d.css(a, "display")) === "none" }, d.expr.filters.visible = function (a) { return !d.expr.filters.hidden(a) }); var br = /%20/g, bs = /\[\]$/, bt = /\r?\n/g, bu = /#.*$/, bv = /^(.*?):[ \t]*([^\r\n]*)\r?$/mg, bw = /^(?:color|date|datetime|email|hidden|month|number|password|range|search|tel|text|time|url|week)$/i, bx = /^(?:about|app|app\-storage|.+\-extension|file|widget):$/, by = /^(?:GET|HEAD)$/, bz = /^\/\//, bA = /\?/, bB = /<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi, bC = /^(?:select|textarea)/i, bD = /\s+/, bE = /([?&])_=[^&]*/, bF = /(^|\-)([a-z])/g, bG = function (a, b, c) { return b + c.toUpperCase() }, bH = /^([\w\+\.\-]+:)(?:\/\/([^\/?#:]*)(?::(\d+))?)?/, bI = d.fn.load, bJ = {}, bK = {}, bL, bM; try { bL = c.location.href } catch (bN) { bL = c.createElement("a"), bL.href = "", bL = bL.href } bM = bH.exec(bL.toLowerCase()) || [], d.fn.extend({ load: function (a, c, e) { if (typeof a !== "string" && bI) return bI.apply(this, arguments); if (!this.length) return this; var f = a.indexOf(" "); if (f >= 0) { var g = a.slice(f, a.length); a = a.slice(0, f) } var h = "GET"; c && (d.isFunction(c) ? (e = c, c = b) : typeof c === "object" && (c = d.param(c, d.ajaxSettings.traditional), h = "POST")); var i = this; d.ajax({ url: a, type: h, dataType: "html", data: c, complete: function (a, b, c) { c = a.responseText, a.isResolved() && (a.done(function (a) { c = a }), i.html(g ? d("<div>").append(c.replace(bB, "")).find(g) : c)), e && i.each(e, [c, b, a]) } }); return this }, serialize: function () { return d.param(this.serializeArray()) }, serializeArray: function () { return this.map(function () { return this.elements ? d.makeArray(this.elements) : this }).filter(function () { return this.name && !this.disabled && (this.checked || bC.test(this.nodeName) || bw.test(this.type)) }).map(function (a, b) { var c = d(this).val(); return c == null ? null : d.isArray(c) ? d.map(c, function (a, c) { return { name: b.name, value: a.replace(bt, "\r\n") } }) : { name: b.name, value: c.replace(bt, "\r\n") } }).get() } }), d.each("ajaxStart ajaxStop ajaxComplete ajaxError ajaxSuccess ajaxSend".split(" "), function (a, b) { d.fn[b] = function (a) { return this.bind(b, a) } }), d.each(["get", "post"], function (a, c) { d[c] = function (a, e, f, g) { d.isFunction(e) && (g = g || f, f = e, e = b); return d.ajax({ type: c, url: a, data: e, success: f, dataType: g }) } }), d.extend({ getScript: function (a, c) { return d.get(a, b, c, "script") }, getJSON: function (a, b, c) { return d.get(a, b, c, "json") }, ajaxSetup: function (a, b) { b ? d.extend(!0, a, d.ajaxSettings, b) : (b = a, a = d.extend(!0, d.ajaxSettings, b)); for (var c in { context: 1, url: 1 }) c in b ? a[c] = b[c] : c in d.ajaxSettings && (a[c] = d.ajaxSettings[c]); return a }, ajaxSettings: { url: bL, isLocal: bx.test(bM[1]), global: !0, type: "GET", contentType: "application/x-www-form-urlencoded", processData: !0, async: !0, accepts: { xml: "application/xml, text/xml", html: "text/html", text: "text/plain", json: "application/json, text/javascript", "*": "*/*" }, contents: { xml: /xml/, html: /html/, json: /json/ }, responseFields: { xml: "responseXML", text: "responseText" }, converters: { "* text": a.String, "text html": !0, "text json": d.parseJSON, "text xml": d.parseXML } }, ajaxPrefilter: bO(bJ), ajaxTransport: bO(bK), ajax: function (a, c) { function v(a, c, l, n) { if (r !== 2) { r = 2, p && clearTimeout(p), o = b, m = n || "", u.readyState = a ? 4 : 0; var q, t, v, w = l ? bR(e, u, l) : b, x, y; if (a >= 200 && a < 300 || a === 304) { if (e.ifModified) { if (x = u.getResponseHeader("Last-Modified")) d.lastModified[k] = x; if (y = u.getResponseHeader("Etag")) d.etag[k] = y } if (a === 304) c = "notmodified", q = !0; else try { t = bS(e, w), c = "success", q = !0 } catch (z) { c = "parsererror", v = z } } else { v = c; if (!c || a) c = "error", a < 0 && (a = 0) } u.status = a, u.statusText = c, q ? h.resolveWith(f, [t, c, u]) : h.rejectWith(f, [u, c, v]), u.statusCode(j), j = b, s && g.trigger("ajax" + (q ? "Success" : "Error"), [u, e, q ? t : v]), i.resolveWith(f, [u, c]), s && (g.trigger("ajaxComplete", [u, e]), --d.active || d.event.trigger("ajaxStop")) } } typeof a === "object" && (c = a, a = b), c = c || {}; var e = d.ajaxSetup({}, c), f = e.context || e, g = f !== e && (f.nodeType || f instanceof d) ? d(f) : d.event, h = d.Deferred(), i = d._Deferred(), j = e.statusCode || {}, k, l = {}, m, n, o, p, q, r = 0, s, t, u = { readyState: 0, setRequestHeader: function (a, b) { r || (l[a.toLowerCase().replace(bF, bG)] = b); return this }, getAllResponseHeaders: function () { return r === 2 ? m : null }, getResponseHeader: function (a) { var c; if (r === 2) { if (!n) { n = {}; while (c = bv.exec(m)) n[c[1].toLowerCase()] = c[2] } c = n[a.toLowerCase()] } return c === b ? null : c }, overrideMimeType: function (a) { r || (e.mimeType = a); return this }, abort: function (a) { a = a || "abort", o && o.abort(a), v(0, a); return this } }; h.promise(u), u.success = u.done, u.error = u.fail, u.complete = i.done, u.statusCode = function (a) { if (a) { var b; if (r < 2) for (b in a) j[b] = [j[b], a[b]]; else b = a[u.status], u.then(b, b) } return this }, e.url = ((a || e.url) + "").replace(bu, "").replace(bz, bM[1] + "//"), e.dataTypes = d.trim(e.dataType || "*").toLowerCase().split(bD), e.crossDomain == null && (q = bH.exec(e.url.toLowerCase()), e.crossDomain = q && (q[1] != bM[1] || q[2] != bM[2] || (q[3] || (q[1] === "http:" ? 80 : 443)) != (bM[3] || (bM[1] === "http:" ? 80 : 443)))), e.data && e.processData && typeof e.data !== "string" && (e.data = d.param(e.data, e.traditional)), bP(bJ, e, c, u); if (r === 2) return !1; s = e.global, e.type = e.type.toUpperCase(), e.hasContent = !by.test(e.type), s && d.active++ === 0 && d.event.trigger("ajaxStart"); if (!e.hasContent) { e.data && (e.url += (bA.test(e.url) ? "&" : "?") + e.data), k = e.url; if (e.cache === !1) { var w = d.now(), x = e.url.replace(bE, "$1_=" + w); e.url = x + (x === e.url ? (bA.test(e.url) ? "&" : "?") + "_=" + w : "") } } if (e.data && e.hasContent && e.contentType !== !1 || c.contentType) l["Content-Type"] = e.contentType; e.ifModified && (k = k || e.url, d.lastModified[k] && (l["If-Modified-Since"] = d.lastModified[k]), d.etag[k] && (l["If-None-Match"] = d.etag[k])), l.Accept = e.dataTypes[0] && e.accepts[e.dataTypes[0]] ? e.accepts[e.dataTypes[0]] + (e.dataTypes[0] !== "*" ? ", */*; q=0.01" : "") : e.accepts["*"]; for (t in e.headers) u.setRequestHeader(t, e.headers[t]); if (e.beforeSend && (e.beforeSend.call(f, u, e) === !1 || r === 2)) { u.abort(); return !1 } for (t in { success: 1, error: 1, complete: 1 }) u[t](e[t]); o = bP(bK, e, c, u); if (o) { u.readyState = 1, s && g.trigger("ajaxSend", [u, e]), e.async && e.timeout > 0 && (p = setTimeout(function () { u.abort("timeout") }, e.timeout)); try { r = 1, o.send(l, v) } catch (y) { status < 2 ? v(-1, y) : d.error(y) } } else v(-1, "No Transport"); return u }, param: function (a, c) { var e = [], f = function (a, b) { b = d.isFunction(b) ? b() : b, e[e.length] = encodeURIComponent(a) + "=" + encodeURIComponent(b) }; c === b && (c = d.ajaxSettings.traditional); if (d.isArray(a) || a.jquery && !d.isPlainObject(a)) d.each(a, function () { f(this.name, this.value) }); else for (var g in a) bQ(g, a[g], c, f); return e.join("&").replace(br, "+") } }), d.extend({ active: 0, lastModified: {}, etag: {} }); var bT = d.now(), bU = /(\=)\?(&|$)|\?\?/i; d.ajaxSetup({ jsonp: "callback", jsonpCallback: function () { return d.expando + "_" + bT++ } }), d.ajaxPrefilter("json jsonp", function (b, c, e) { var f = typeof b.data === "string"; if (b.dataTypes[0] === "jsonp" || c.jsonpCallback || c.jsonp != null || b.jsonp !== !1 && (bU.test(b.url) || f && bU.test(b.data))) { var g, h = b.jsonpCallback = d.isFunction(b.jsonpCallback) ? b.jsonpCallback() : b.jsonpCallback, i = a[h], j = b.url, k = b.data, l = "$1" + h + "$2", m = function () { a[h] = i, g && d.isFunction(i) && a[h](g[0]) }; b.jsonp !== !1 && (j = j.replace(bU, l), b.url === j && (f && (k = k.replace(bU, l)), b.data === k && (j += (/\?/.test(j) ? "&" : "?") + b.jsonp + "=" + h))), b.url = j, b.data = k, a[h] = function (a) { g = [a] }, e.then(m, m), b.converters["script json"] = function () { g || d.error(h + " was not called"); return g[0] }, b.dataTypes[0] = "json"; return "script" } }), d.ajaxSetup({ accepts: { script: "text/javascript, application/javascript, application/ecmascript, application/x-ecmascript" }, contents: { script: /javascript|ecmascript/ }, converters: { "text script": function (a) { d.globalEval(a); return a } } }), d.ajaxPrefilter("script", function (a) { a.cache === b && (a.cache = !1), a.crossDomain && (a.type = "GET", a.global = !1) }), d.ajaxTransport("script", function (a) { if (a.crossDomain) { var d, e = c.head || c.getElementsByTagName("head")[0] || c.documentElement; return { send: function (f, g) { d = c.createElement("script"), d.async = "async", a.scriptCharset && (d.charset = a.scriptCharset), d.src = a.url, d.onload = d.onreadystatechange = function (a, c) { if (!d.readyState || /loaded|complete/.test(d.readyState)) d.onload = d.onreadystatechange = null, e && d.parentNode && e.removeChild(d), d = b, c || g(200, "success") }, e.insertBefore(d, e.firstChild) }, abort: function () { d && d.onload(0, 1) } } } }); var bV = d.now(), bW, bX; d.ajaxSettings.xhr = a.ActiveXObject ? function () { return !this.isLocal && bZ() || b$() } : bZ, bX = d.ajaxSettings.xhr(), d.support.ajax = !!bX, d.support.cors = bX && "withCredentials" in bX, bX = b, d.support.ajax && d.ajaxTransport(function (a) { if (!a.crossDomain || d.support.cors) { var c; return { send: function (e, f) { var g = a.xhr(), h, i; a.username ? g.open(a.type, a.url, a.async, a.username, a.password) : g.open(a.type, a.url, a.async); if (a.xhrFields) for (i in a.xhrFields) g[i] = a.xhrFields[i]; a.mimeType && g.overrideMimeType && g.overrideMimeType(a.mimeType), !a.crossDomain && !e["X-Requested-With"] && (e["X-Requested-With"] = "XMLHttpRequest"); try { for (i in e) g.setRequestHeader(i, e[i]) } catch (j) { } g.send(a.hasContent && a.data || null), c = function (e, i) { var j, k, l, m, n; try { if (c && (i || g.readyState === 4)) { c = b, h && (g.onreadystatechange = d.noop, delete bW[h]); if (i) g.readyState !== 4 && g.abort(); else { j = g.status, l = g.getAllResponseHeaders(), m = {}, n = g.responseXML, n && n.documentElement && (m.xml = n), m.text = g.responseText; try { k = g.statusText } catch (o) { k = "" } j || !a.isLocal || a.crossDomain ? j === 1223 && (j = 204) : j = m.text ? 200 : 404 } } } catch (p) { i || f(-1, p) } m && f(j, k, m, l) }, a.async && g.readyState !== 4 ? (bW || (bW = {}, bY()), h = bV++, g.onreadystatechange = bW[h] = c) : c() }, abort: function () { c && c(0, 1) } } } }); var b_ = {}, ca = /^(?:toggle|show|hide)$/, cb = /^([+\-]=)?([\d+.\-]+)([a-z%]*)$/i, cc, cd = [["height", "marginTop", "marginBottom", "paddingTop", "paddingBottom"], ["width", "marginLeft", "marginRight", "paddingLeft", "paddingRight"], ["opacity"]]; d.fn.extend({ show: function (a, b, c) { var e, f; if (a || a === 0) return this.animate(ce("show", 3), a, b, c); for (var g = 0, h = this.length; g < h; g++) e = this[g], f = e.style.display, !d._data(e, "olddisplay") && f === "none" && (f = e.style.display = ""), f === "" && d.css(e, "display") === "none" && d._data(e, "olddisplay", cf(e.nodeName)); for (g = 0; g < h; g++) { e = this[g], f = e.style.display; if (f === "" || f === "none") e.style.display = d._data(e, "olddisplay") || "" } return this }, hide: function (a, b, c) { if (a || a === 0) return this.animate(ce("hide", 3), a, b, c); for (var e = 0, f = this.length; e < f; e++) { var g = d.css(this[e], "display"); g !== "none" && !d._data(this[e], "olddisplay") && d._data(this[e], "olddisplay", g) } for (e = 0; e < f; e++) this[e].style.display = "none"; return this }, _toggle: d.fn.toggle, toggle: function (a, b, c) { var e = typeof a === "boolean"; d.isFunction(a) && d.isFunction(b) ? this._toggle.apply(this, arguments) : a == null || e ? this.each(function () { var b = e ? a : d(this).is(":hidden"); d(this)[b ? "show" : "hide"]() }) : this.animate(ce("toggle", 3), a, b, c); return this }, fadeTo: function (a, b, c, d) { return this.filter(":hidden").css("opacity", 0).show().end().animate({ opacity: b }, a, c, d) }, animate: function (a, b, c, e) { var f = d.speed(b, c, e); if (d.isEmptyObject(a)) return this.each(f.complete); return this[f.queue === !1 ? "each" : "queue"](function () { var b = d.extend({}, f), c, e = this.nodeType === 1, g = e && d(this).is(":hidden"), h = this; for (c in a) { var i = d.camelCase(c); c !== i && (a[i] = a[c], delete a[c], c = i); if (a[c] === "hide" && g || a[c] === "show" && !g) return b.complete.call(this); if (e && (c === "height" || c === "width")) { b.overflow = [this.style.overflow, this.style.overflowX, this.style.overflowY]; if (d.css(this, "display") === "inline" && d.css(this, "float") === "none") if (d.support.inlineBlockNeedsLayout) { var j = cf(this.nodeName); j === "inline" ? this.style.display = "inline-block" : (this.style.display = "inline", this.style.zoom = 1) } else this.style.display = "inline-block" } d.isArray(a[c]) && ((b.specialEasing = b.specialEasing || {})[c] = a[c][1], a[c] = a[c][0]) } b.overflow != null && (this.style.overflow = "hidden"), b.curAnim = d.extend({}, a), d.each(a, function (c, e) { var f = new d.fx(h, b, c); if (ca.test(e)) f[e === "toggle" ? g ? "show" : "hide" : e](a); else { var i = cb.exec(e), j = f.cur(); if (i) { var k = parseFloat(i[2]), l = i[3] || (d.cssNumber[c] ? "" : "px"); l !== "px" && (d.style(h, c, (k || 1) + l), j = (k || 1) / f.cur() * j, d.style(h, c, j + l)), i[1] && (k = (i[1] === "-=" ? -1 : 1) * k + j), f.custom(j, k, l) } else f.custom(j, e, "") } }); return !0 }) }, stop: function (a, b) { var c = d.timers; a && this.queue([]), this.each(function () { for (var a = c.length - 1; a >= 0; a--) c[a].elem === this && (b && c[a](!0), c.splice(a, 1)) }), b || this.dequeue(); return this } }), d.each({ slideDown: ce("show", 1), slideUp: ce("hide", 1), slideToggle: ce("toggle", 1), fadeIn: { opacity: "show" }, fadeOut: { opacity: "hide" }, fadeToggle: { opacity: "toggle" } }, function (a, b) { d.fn[a] = function (a, c, d) { return this.animate(b, a, c, d) } }), d.extend({ speed: function (a, b, c) { var e = a && typeof a === "object" ? d.extend({}, a) : { complete: c || !c && b || d.isFunction(a) && a, duration: a, easing: c && b || b && !d.isFunction(b) && b }; e.duration = d.fx.off ? 0 : typeof e.duration === "number" ? e.duration : e.duration in d.fx.speeds ? d.fx.speeds[e.duration] : d.fx.speeds._default, e.old = e.complete, e.complete = function () { e.queue !== !1 && d(this).dequeue(), d.isFunction(e.old) && e.old.call(this) }; return e }, easing: { linear: function (a, b, c, d) { return c + d * a }, swing: function (a, b, c, d) { return (-Math.cos(a * Math.PI) / 2 + .5) * d + c } }, timers: [], fx: function (a, b, c) { this.options = b, this.elem = a, this.prop = c, b.orig || (b.orig = {}) } }), d.fx.prototype = { update: function () { this.options.step && this.options.step.call(this.elem, this.now, this), (d.fx.step[this.prop] || d.fx.step._default)(this) }, cur: function () { if (this.elem[this.prop] != null && (!this.elem.style || this.elem.style[this.prop] == null)) return this.elem[this.prop]; var a, b = d.css(this.elem, this.prop); return isNaN(a = parseFloat(b)) ? !b || b === "auto" ? 0 : b : a }, custom: function (a, b, c) { function g(a) { return e.step(a) } var e = this, f = d.fx; this.startTime = d.now(), this.start = a, this.end = b, this.unit = c || this.unit || (d.cssNumber[this.prop] ? "" : "px"), this.now = this.start, this.pos = this.state = 0, g.elem = this.elem, g() && d.timers.push(g) && !cc && (cc = setInterval(f.tick, f.interval)) }, show: function () { this.options.orig[this.prop] = d.style(this.elem, this.prop), this.options.show = !0, this.custom(this.prop === "width" || this.prop === "height" ? 1 : 0, this.cur()), d(this.elem).show() }, hide: function () { this.options.orig[this.prop] = d.style(this.elem, this.prop), this.options.hide = !0, this.custom(this.cur(), 0) }, step: function (a) { var b = d.now(), c = !0; if (a || b >= this.options.duration + this.startTime) { this.now = this.end, this.pos = this.state = 1, this.update(), this.options.curAnim[this.prop] = !0; for (var e in this.options.curAnim) this.options.curAnim[e] !== !0 && (c = !1); if (c) { if (this.options.overflow != null && !d.support.shrinkWrapBlocks) { var f = this.elem, g = this.options; d.each(["", "X", "Y"], function (a, b) { f.style["overflow" + b] = g.overflow[a] }) } this.options.hide && d(this.elem).hide(); if (this.options.hide || this.options.show) for (var h in this.options.curAnim) d.style(this.elem, h, this.options.orig[h]); this.options.complete.call(this.elem) } return !1 } var i = b - this.startTime; this.state = i / this.options.duration; var j = this.options.specialEasing && this.options.specialEasing[this.prop], k = this.options.easing || (d.easing.swing ? "swing" : "linear"); this.pos = d.easing[j || k](this.state, i, 0, 1, this.options.duration), this.now = this.start + (this.end - this.start) * this.pos, this.update(); return !0 } }, d.extend(d.fx, { tick: function () { var a = d.timers; for (var b = 0; b < a.length; b++) a[b]() || a.splice(b--, 1); a.length || d.fx.stop() }, interval: 13, stop: function () { clearInterval(cc), cc = null }, speeds: { slow: 600, fast: 200, _default: 400 }, step: { opacity: function (a) { d.style(a.elem, "opacity", a.now) }, _default: function (a) { a.elem.style && a.elem.style[a.prop] != null ? a.elem.style[a.prop] = (a.prop === "width" || a.prop === "height" ? Math.max(0, a.now) : a.now) + a.unit : a.elem[a.prop] = a.now } } }), d.expr && d.expr.filters && (d.expr.filters.animated = function (a) { return d.grep(d.timers, function (b) { return a === b.elem }).length }); var cg = /^t(?:able|d|h)$/i, ch = /^(?:body|html)$/i; "getBoundingClientRect" in c.documentElement ? d.fn.offset = function (a) { var b = this[0], c; if (a) return this.each(function (b) { d.offset.setOffset(this, a, b) }); if (!b || !b.ownerDocument) return null; if (b === b.ownerDocument.body) return d.offset.bodyOffset(b); try { c = b.getBoundingClientRect() } catch (e) { } var f = b.ownerDocument, g = f.documentElement; if (!c || !d.contains(g, b)) return c ? { top: c.top, left: c.left } : { top: 0, left: 0 }; var h = f.body, i = ci(f), j = g.clientTop || h.clientTop || 0, k = g.clientLeft || h.clientLeft || 0, l = i.pageYOffset || d.support.boxModel && g.scrollTop || h.scrollTop, m = i.pageXOffset || d.support.boxModel && g.scrollLeft || h.scrollLeft, n = c.top + l - j, o = c.left + m - k; return { top: n, left: o } } : d.fn.offset = function (a) { var b = this[0]; if (a) return this.each(function (b) { d.offset.setOffset(this, a, b) }); if (!b || !b.ownerDocument) return null; if (b === b.ownerDocument.body) return d.offset.bodyOffset(b); d.offset.initialize(); var c, e = b.offsetParent, f = b, g = b.ownerDocument, h = g.documentElement, i = g.body, j = g.defaultView, k = j ? j.getComputedStyle(b, null) : b.currentStyle, l = b.offsetTop, m = b.offsetLeft; while ((b = b.parentNode) && b !== i && b !== h) { if (d.offset.supportsFixedPosition && k.position === "fixed") break; c = j ? j.getComputedStyle(b, null) : b.currentStyle, l -= b.scrollTop, m -= b.scrollLeft, b === e && (l += b.offsetTop, m += b.offsetLeft, d.offset.doesNotAddBorder && (!d.offset.doesAddBorderForTableAndCells || !cg.test(b.nodeName)) && (l += parseFloat(c.borderTopWidth) || 0, m += parseFloat(c.borderLeftWidth) || 0), f = e, e = b.offsetParent), d.offset.subtractsBorderForOverflowNotVisible && c.overflow !== "visible" && (l += parseFloat(c.borderTopWidth) || 0, m += parseFloat(c.borderLeftWidth) || 0), k = c } if (k.position === "relative" || k.position === "static") l += i.offsetTop, m += i.offsetLeft; d.offset.supportsFixedPosition && k.position === "fixed" && (l += Math.max(h.scrollTop, i.scrollTop), m += Math.max(h.scrollLeft, i.scrollLeft)); return { top: l, left: m } }, d.offset = { initialize: function () { var a = c.body, b = c.createElement("div"), e, f, g, h, i = parseFloat(d.css(a, "marginTop")) || 0, j = "<div style='position:absolute;top:0;left:0;margin:0;border:5px solid #000;padding:0;width:1px;height:1px;'><div></div></div><table style='position:absolute;top:0;left:0;margin:0;border:5px solid #000;padding:0;width:1px;height:1px;' cellpadding='0' cellspacing='0'><tr><td></td></tr></table>"; d.extend(b.style, { position: "absolute", top: 0, left: 0, margin: 0, border: 0, width: "1px", height: "1px", visibility: "hidden" }), b.innerHTML = j, a.insertBefore(b, a.firstChild), e = b.firstChild, f = e.firstChild, h = e.nextSibling.firstChild.firstChild, this.doesNotAddBorder = f.offsetTop !== 5, this.doesAddBorderForTableAndCells = h.offsetTop === 5, f.style.position = "fixed", f.style.top = "20px", this.supportsFixedPosition = f.offsetTop === 20 || f.offsetTop === 15, f.style.position = f.style.top = "", e.style.overflow = "hidden", e.style.position = "relative", this.subtractsBorderForOverflowNotVisible = f.offsetTop === -5, this.doesNotIncludeMarginInBodyOffset = a.offsetTop !== i, a.removeChild(b), d.offset.initialize = d.noop }, bodyOffset: function (a) { var b = a.offsetTop, c = a.offsetLeft; d.offset.initialize(), d.offset.doesNotIncludeMarginInBodyOffset && (b += parseFloat(d.css(a, "marginTop")) || 0, c += parseFloat(d.css(a, "marginLeft")) || 0); return { top: b, left: c } }, setOffset: function (a, b, c) { var e = d.css(a, "position"); e === "static" && (a.style.position = "relative"); var f = d(a), g = f.offset(), h = d.css(a, "top"), i = d.css(a, "left"), j = (e === "absolute" || e === "fixed") && d.inArray("auto", [h, i]) > -1, k = {}, l = {}, m, n; j && (l = f.position()), m = j ? l.top : parseInt(h, 10) || 0, n = j ? l.left : parseInt(i, 10) || 0, d.isFunction(b) && (b = b.call(a, c, g)), b.top != null && (k.top = b.top - g.top + m), b.left != null && (k.left = b.left - g.left + n), "using" in b ? b.using.call(a, k) : f.css(k) } }, d.fn.extend({ position: function () { if (!this[0]) return null; var a = this[0], b = this.offsetParent(), c = this.offset(), e = ch.test(b[0].nodeName) ? { top: 0, left: 0 } : b.offset(); c.top -= parseFloat(d.css(a, "marginTop")) || 0, c.left -= parseFloat(d.css(a, "marginLeft")) || 0, e.top += parseFloat(d.css(b[0], "borderTopWidth")) || 0, e.left += parseFloat(d.css(b[0], "borderLeftWidth")) || 0; return { top: c.top - e.top, left: c.left - e.left } }, offsetParent: function () { return this.map(function () { var a = this.offsetParent || c.body; while (a && (!ch.test(a.nodeName) && d.css(a, "position") === "static")) a = a.offsetParent; return a }) } }), d.each(["Left", "Top"], function (a, c) { var e = "scroll" + c; d.fn[e] = function (c) { var f = this[0], g; if (!f) return null; if (c !== b) return this.each(function () { g = ci(this), g ? g.scrollTo(a ? d(g).scrollLeft() : c, a ? c : d(g).scrollTop()) : this[e] = c }); g = ci(f); return g ? "pageXOffset" in g ? g[a ? "pageYOffset" : "pageXOffset"] : d.support.boxModel && g.document.documentElement[e] || g.document.body[e] : f[e] } }), d.each(["Height", "Width"], function (a, c) { var e = c.toLowerCase(); d.fn["inner" + c] = function () { return this[0] ? parseFloat(d.css(this[0], e, "padding")) : null }, d.fn["outer" + c] = function (a) { return this[0] ? parseFloat(d.css(this[0], e, a ? "margin" : "border")) : null }, d.fn[e] = function (a) { var f = this[0]; if (!f) return a == null ? null : this; if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c[e](a.call(this, b, c[e]())) }); if (d.isWindow(f)) { var g = f.document.documentElement["client" + c]; return f.document.compatMode === "CSS1Compat" && g || f.document.body["client" + c] || g } if (f.nodeType === 9) return Math.max(f.documentElement["client" + c], f.body["scroll" + c], f.documentElement["scroll" + c], f.body["offset" + c], f.documentElement["offset" + c]); if (a === b) { var h = d.css(f, e), i = parseFloat(h); return d.isNaN(i) ? h : i } return this.css(e, typeof a === "string" ? a : a + "px") } }), a.jQuery = a.$ = d })(window);
              /* jQuery Floating Scrollbar - v0.4 - 02/28/2011 */
              (function ($) { var win = $(this), html = $('html'), elems = $([]), current, previous, scroller = $('<div id="floating-scrollbar"><div/></div>'), scrollerInner = scroller.children(); scroller.hide().css({ position: 'fixed', bottom: 0, height: '30px', overflowX: 'auto', overflowY: 'hidden' }).scroll(function () { current && current.scrollLeft(scroller.scrollLeft()) }); scrollerInner.css({ border: '1px solid #fff', opacity: 0.01 }); $.fn.floatingScrollbar = function (state) { if (state === false) { elems = elems.not(this); this.unbind('scroll', scrollCurrent); if (!elems.length) { scroller.detach(); win.unbind('resize scroll', update) } } else if (this.length) { if (!elems.length) { win.resize(update).scroll(update) } elems = elems.add(this) } update(); return this }; $.floatingScrollbarUpdate = update; function setState(state) { scroller.toggle(!!state) } function scrollCurrent() { current && scroller.scrollLeft(current.scrollLeft()) } function update() { previous = current; current = null; elems.each(function () { var elem = $(this), top = elem.offset().top, bottom = top + elem.height(), viewportBottom = win.scrollTop() + win.height(), topOffset = 30; if (top + topOffset < viewportBottom && bottom > viewportBottom) { current = elem; return false } }); if (!current) { setState(); return } var scroll = current.scrollLeft(), scrollMax = current.scrollLeft(90019001).scrollLeft(), widthOuter = current.innerWidth(), widthInner = widthOuter + scrollMax; current.scrollLeft(scroll); if (widthInner <= widthOuter) { setState(); return } setState(true); if (!previous || previous[0] !== current[0]) { previous && previous.unbind('scroll', scrollCurrent); current.scroll(scrollCurrent).after(scroller) } scroller.css({ left: current.offset().left - win.scrollLeft(), width: widthOuter }).scrollLeft(scroll); scrollerInner.width(widthInner) } })(jQuery); $(function () { $('.sh .highlight, .sample').floatingScrollbar() })
              /* Vastus saatekirjale */
              function printpage() { window.print() } function toggleVisibleListWithLink(e) { var t = $("[id=div_" + e + "_1").is(":visible"); if (t) { $("[id^=div_" + e + "_").hide(); $("[id^=check_" + e + "_").removeAttr("checked") } else { $("[id^=div_" + e + "_").show(); $("[id^=check_" + e + "_").attr("checked", "checked") } } function show_all_hidden_data() { $("[id$=-list-link]").click(); $("[id=show-ref-link]").click(); $(".div_show_only_in_print").css("display", "block"); $(".show_text_in_print").css("display", "inline"); $(".show_table_row_in_print").css("display", "table-row"); $(".show_cell_only_in_print").css("display", "table-cell"); var e = $("#show-all-hidden-link b"); e.text(e.attr("status_text").split(";")[1]); $("#show-all-hidden-link").attr("href", "javascript:hide_all_hidden_data()") } function hide_all_hidden_data() { $("[id$=-list-link]").click(); $("[id=show-ref-link]").click(); $(".div_show_only_in_print").css("display", "none"); $(".show_text_in_print").css("display", "none"); $(".show_table_row_in_print").css("display", "none"); $(".show_cell_only_in_print").css("display", "none"); var e = $("#show-all-hidden-link b"); e.text(e.attr("status_text").split(";")[0]); $("#show-all-hidden-link").attr("href", "javascript:show_all_hidden_data()") } String.prototype.format = function () { var e = arguments; return this.replace(/{(\d+)}/g, function (t, n) { return typeof e[n] != "undefined" ? e[n] : "" }) }; var initListLink = function () { $("[id$=-list-link]").live("click", function () { var e = $(this); var t = e.attr("id").substring(0, e.attr("id").indexOf("-")); var n = e.closest("table"); var r = e.attr("status_text").split(";"); if (e.text() == r[0]) { n.find(".openable[id^=div_{0}]".format(t)).show(); n.find("[id^=check_{0}_]".format(t)).attr("checked", "checked"); e.text(r[1]) } else { n.find(".openable[id^=div_{0}]".format(t)).hide(); n.find("[id^=check_{0}_]".format(t)).removeAttr("checked"); e.text(r[0]) } }) }; var initShowRefLink = function () { $("[id=show-ref-link]").live("click", function () { var e = $(this); var t = e.attr("status_text").split(";"); $("#analysis_table td:nth-child(4),#analysis_table th:nth-child(4)").toggle(); if ($("#analysis_table td:nth-child(4),#analysis_table th:nth-child(4)").is(":visible")) { $("#analysis_table_container").css("width", "525px"); $("#analysis_table_container").css("margin-left", "500px"); e.html("<b>{0}</b>".format(t[1])) } else { $("#analysis_table_container").css("width", "698px"); $("#analysis_table_container").css("margin-left", "327px"); e.html("<b>{0}</b>".format(t[0])) } }) }; var initAnalyses = function () { $("#check_analysis_all_col").change(function () { if (this.checked) { $("#analysis_table tr:nth-child(1) td:nth-child(n+5) input").attr("checked", true); $("#analysis_table td:nth-child(n+5),#analysis_table th:nth-child(n+5)").addClass("show_col_in_print") } if (!this.checked) { $("#analysis_table tr:nth-child(1) td:nth-child(n+5) input").attr("checked", false); $("#analysis_table  td:nth-child(n+5),#analysis_table th:nth-child(n+5)").removeClass("show_col_in_print") } }); $("#check_analysis_all_row").change(function () { if (this.checked) { $("#analysis_table tr:nth-child(n+3) td:nth-child(1) input").attr("checked", true); $("#analysis_table tr").addClass("show_row_in_print") } if (!this.checked) { $("#analysis_table tr:nth-child(n+3) td:nth-child(1) input").attr("checked", false); $("#analysis_table tr").removeClass("show_row_in_print") } }); setTimeout(function () { $("#analysis_table").find("tr").each(function () { var e = $(this); var t = e.outerHeight(); if (e.index() < 2) { return true } e.find("td").each(function () { var e = $(this); if (e.index() < 4) { e.css({ "word-wrap": "break-word" }); e.css({ height: "auto" }) } else { return false } }); var t = e.outerHeight(); e.find("td").each(function () { var e = $(this); var n = parseInt(e.css("height").replace("px", "")) + parseInt(e.css("padding-bottom").replace("px", "")) + parseInt(e.css("padding-top").replace("px", "")); if (e.index() < 4) { if (t < n) { t = n } } else { return false } }); e.css({ height: t + "px" }); e.find("td").each(function () { var e = $(this); if (e.index() < 4) { e.css({ height: "inherit" }) } else { return false } }) }) }, 10) }; var row_list = []; var col_list = []; $(document).ready(function () { initListLink(); initShowRefLink(); $("#analysis_table tr td input").attr("checked", true); $("#analysis_table tr th input").attr("checked", true); $("#analysis_table td,#analysis_table th").addClass("show_col_in_print"); $("#analysis_table tr").addClass("show_row_in_print"); $('input[type="checkbox"]').change(function () { var e = this.id.split("_"); if (e[1] == "uuring" || e[1] == "radioloogiauuring" || e[1] == "radioloogiaulesvote" || e[1] == "patoloogiauuring" || e[1] == "analys") { $("[id=div_" + e[1] + "_" + e[2] + "]").toggle() } if (e[2] == "col") { var t = parseInt(e[3]) + 6; if (this.checked) { $("#analysis_table td:nth-child(" + t + "),#analysis_table th:nth-child(" + t + ")").addClass("show_col_in_print") } if (!this.checked) { $("#analysis_table td:nth-child(" + t + "),#analysis_table th:nth-child(" + t + ")").removeClass("show_col_in_print") } } if (e[2] == "row") { var t = parseInt(e[3]) + 2; if (this.checked) { $("#analysis_table tr:nth-child(2)").addClass("show_row_in_print"); $("#analysis_table tr:nth-child(" + t + ")").addClass("show_row_in_print") } if (!this.checked) { $("#analysis_table tr:nth-child(2)").addClass("show_row_in_print"); $("#analysis_table tr:nth-child(" + t + ")").removeClass("show_row_in_print") } } }); initAnalyses() }); $(function () { $(".sample").floatingScrollbar() })
            ]]></xsl:text>
				</script>
				<style type="text/css">
          <!-- Taavi 20.03.2015 : MANTIS 2971 - lisada rida .text_content {white-space:pre-line;} -->
          .text_content {white-space:pre-line;}
          html,body,div,span,applet,object,iframe,h1,h2,h3,h4,h5,h6,p,blockquote,pre,a,abbr,acronym,address,big,cite,code,del,dfn,em,img,ins,kbd,q,s,samp,small,strike,strong,sub,sup,tt,var,u,i,center,dl,dt,dd,ol,ul,li,fieldset,form,label,legend,table,caption,tbody,tfoot,thead,tr,th,td,article,aside,canvas,details,embed,figure,figcaption,footer,header,hgroup,menu,nav,output,ruby,section,summary,time,mark,audio,video{border:0;font-size:100%;font:inherit;vertical-align:baseline;margin:0;padding:0}
          article,aside,details,figcaption,figure,footer,header,hgroup,menu,nav,section{display:block}
          body{line-height:1;font-family:helvetica, arial;color:#444e52}
          ol,ul{list-style:none}
          blockquote,q{quotes:none}
          blockquote:before,blockquote:after,q:before,q:after{content:none}
          table{border-collapse:collapse;border-spacing:0}
          html{width:100%}
          img{display:block;margin-left:auto;margin-right:auto}
          h1{color:#0094bb;font-size:48px;font-weight:700;text-transform:uppercase}
          h2{font-size:24px;font-weight:700;margin-bottom:10px}
          .no-bottom-margin{margin-bottom:0}
          h2:not(.inEnd){margin-top:0}
          .spanCode{color:#cdcdcd;font-size:34px;font-weight:700}
          .spanDate{color:#0094BB}
          hr{width:1024px;overflow:hidden;margin:20px auto}
          #show-all-hidden-link{margin-bottom:15px}
          ul li a:hover,ul li a:visited:hover{color:inherit}
          a:hover{color:#994343}
          .tableWholePage{width:100%;overflow-x:auto}
          .tableWholePage td,.tableWholePage th{padding-top:6px;padding-bottom:6px}
          .tableWholePage th{text-align:left;font-size:12px;font-weight:700;vertical-align:middle;padding-left:10px;background-color:#fff}
          .tableWholePage tr:not(.subHeader) td{font-size:16px;vertical-align:middle;background-color:#fff;padding-left:10px;padding-right:10px}
          .tableWholePage tr:not(.trOpen) th,.tableWholePage tr:not(.trOpen) td{height:30px}
          .trOpen td{background-color:#f2f2f2;text-align:left;margin:0;padding:0}
          .tableWholePage tr.trOpen th,.tableWholePage tr.trOpen td{background-color:#f2f2f2;padding-left:20px}
          table.tableWholePage tr:not(.subHeader) td,table.tableWholePage tr th{border:1px solid #d5d9dc}
          .table-with-list-link{
				/*mozilla fix*/
				border: 1px solid #d5d9dc;
				
			}
          table.tableWholePage{border-collapse:collapse}
          .subHeader,.subHeader td{font-size:16px;vertical-align:middle;font-weight:700}
          .lighter_text{font-weight:lighter}
          .subHeader td{height:40px}
          .check-box-center tr:not(.trOpen) td:last-child,.check-box-center tr:not(.trOpen) th:last-child{text-align:center;width:90px}
          #wholeWrapper{width:100%;height:100%}
          #side_bar{top: 0;bottom: 0;overflow: hidden;position: fixed;width: 110px;background-image:url(data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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);text-align:center}
          ul li{text-align:center;margin-left:auto;margin-right:auto;width:110px;display:block;margin-top:10px}
          ul:first-child{padding-top:15px}
          ul li a,ul li a:visited{display:inline-block;color:#444e52;font-size:12px;font-weight:bolder;text-decoration:none;width:110px}
          ul li a span{display:block;vertical-align:bottom}
          ul li span{font-weight:bolder;font-size:12px}
          #menu-list-container{position:absolute;width:127px;top:0;bottom:170px;overflow-y:auto;}
		  .icon-container{ background-repeat: no-repeat; background-position: center center; height: 45px; margin: 0 auto; width: 45px; background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6jGzhsAAAGsUlEQVR42tSZa2wUVRSA77x22wIt2y1QaAsqKaBBDKUgUKAUDI8IxJBCGkDQpFHRBLBijCRgVIKaaNEEg4g/KBFCgCAiRBGlFNqgUGkC0vDwSYhQaJfWwm5n5+U5dx6d3e4u7T5we9PTmbmZueebs+fec84dRtM00tsaH+sAhVOKRzOElBCGmQTHUdA1DM4z4MiBKETT2uD4N5jmEpyfhmM1XP9KDGPV153ssU4mGksDaBbDMC+CrGAIkw+Q8IeCI8LRdi8dHXSgGk3/B33aVTivAtlWX1vTnFBogM0EuA0IzLJsCsOwhGUBkmUNaFYHD8LWWVUKrakqUVWNXquq2oHgIO8AvCfu0OOnTl8OoJUA5oYjYTkE5ghrATOdVg4ydae1dVEpuEJUhYLjC7TAseLsqRM74wI9fkpxX7DkZwC3lEJyHOE4A9YObA7IMF3GsOswwXWLq0RREF7RX0JVd0H/S2dra+5GDQ3WHcBx7Hdg3QKO4wnHcwHWJUHA3W2Wb9usrsggioxWP6co6hyw+u0eQyMwz3N1AJzP8QAM0GhlNgbYcPAqiqJDKzIFvyrLSlE48JDQANxXEARYi5ixvNAJzMQJNhS8ZgOXJRl7GyRJmgbgXVyFDTWIw+HYbgHziQU25wEKnS+gD/Wifp2ja+sCPWFayXJ46zITmLP7cAIbhQY9qM8ERw7kiegecEOm0+n8AyMazwuWhbEtXVz62/y5s5ugP+zM9Xq93NEfjw/ctXf/8Fhekk5OcBVZltB32kRRfOTMyWpPyDCelpa6UZZVAOYDgAueGHP7+WVL1sHpMRA5nLL+GekpcF/JhYuNW89fbHRHC265ChhUlqQM5ILul7tAg5WzHA5nOV3WbD6Mb+3OdDXALftCKZg8Y5ahCXyNYe/Cs/smT5zwOljITWKApr5LwVWwuFIOfBvA2s0B0BnpGat9oijQddgANmd1a2vrjXAK6E9oThCMlPCS77/9Fka2e92FFP1+du+Bg4Ordu/JN4GptZEBeBRGFZAPutcHu0e5GekCLATQCiYLEfwvcOkipGjmrC0sx2/Rx4oMXPPtYeJ0OIRnyxbPqz5Zu+Pa9evplluZk5PjKJ8JTVePidNnjvaJHdlsiLBsBoAIi6wleoTDCSQTSfITv18kkhhZjIY/11dOp8Nj12UthcCFfMhpWXpY3tBFN27dorkEiXFpM0Mzg79AD8fyQ8PElQl0cMqFbjssb3Ap5uLU0gzLzAhl5SiIdYsbyZBqJkMRJPh5K+8OYW3gnGm5h+gXhycy4vXopYkWNmIipwV99543838HDih1Qi+DyGlBS37JQZIFOvzirXOa0OBJRnnHJCmvXhEhpwUNkUwjSW5oI+JqFnRKSorcG/Y7TE4K7XL19/YGaJOTQg9wu5tJsm80aQanCZ2TM+SyFlQ1JxUv3eAhJDcn55IF/djIEcdIsu/pAd+jI/N/sKDnzZ3z9YAsty+ZmZEPOe014p9PFo67nMzugXzIGVDYzp8753PIW9VQ4C2eOwMTDTax5Cmm2eNxB8cL5EEu5AtV2GZs+rDy/PGaU0Npimo8gPsQkI3JYoe4Eg4noC/uazpkcH2gAn9BEByreEEIqP4xY5xRPPXaurUVY+CyLbhyaVtWtvjTn87Wb/T6OgR72QPsPMux23HL2V6pxCfQmfkya8B2phNoNChqJeQygbvsewzNzd26ZFHpBXMlMbdvsdzBCh23FQSwBB9X0fc46A4AhWYDVgzkQa5IXwLay0oXvgnl/84zv5wbZN/5oZU5d5/SK5aEiGUCgNHKEwrHNSEPct1vW+z7tate2ZaXm9OOD9rBeWPbKu7CBe7Gol7UjxzI091d09QbN5u2Vqxbv6i5pSXtQS9xWW63t3LTu/sGZw9aCZe+bm1A4o3wwJrN7208kpczpP1BAqM+1Iv6QwF350tA/3/b2z/6YPMnT/9cr/t4YgNIQdMbr64+kt6v32vQ1RrVlwDTVUAqDhw6vKxq957hXp9PiDdwWmqqtGJJ2e8LF8z7Ei4rw1m4J9BmmwWRcc0XO3Y+Xl1bN0RRFDZWWIx0JVOK/il/bvkFd6br41CTLlZobP1AVsDkXLj/4KGHaupOZ8N5ahQTzVdcNOlm6TML/oLzA9BVFbysxRPaCvmYroDMbrx8ZWT9uQbXpStX02HFSfPcueP0dXTwMC5MAUZLhRIp0+USYWJ5R43IbyssGNsKqTAmP0dBvrFHukRD29vDIGMxLcegCpIN0sdYmVRj9/QmyDWQRpAGM1uLOhj1xg/6/wkwAMlsZvy4rOccAAAAAElFTkSuQmCC');}
		  #menu{ padding: 15px 0 0 0;overflow:hidden;text-align:center;width:110px;}
		  #menu li{ margin: 10px 0; display: list-item;}
		  #menu li a:hover .icon-container { background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAHLiaCiAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAACxMAAAsTAQCanBgAAAfsSURBVFhH3VlrTFRXEL4SrKGKYKhSbC1FW4NpmvSHtWliYqqJfzTWNKbWKL6rgigKIlQwvEVEQR4+8LGV+kAealVEKyJqUSo2otVqaYpAfVNfII+wwN7Od+4562X37rLg0pBO8oV775mZM2fOzJw5i2Sd0k7LUnqhAjwbafVW1QtR3EFZMhgMRWYDySf4+1qd7DHDbyyDT+BYKXy3MiDLcqRxjoRDHaW1SXADQg17UZPx3dqA0SJCR0axcvpL63LiX1WUeESWUn9SmPAX7yEmi2eEwdgsaHHnuMmEBDC+Kk0RpMEd7KOpG9WE8aR8o8BXNgnAPEEkFMY+WoKa2ZRIeAnhH0INwYt/fk16PyBWJ20uUKIMwHPUPtnNJyCDsyj0wbb8Vk2bgY1H5Td9oxsZI9nmLKWcpPCS59Iz/O5pJrAumy8UUyb+aHHVJLyN8QSlEA8krTPHMp7vMrrAHLazC8zYbXopkpKOy2/NDc5Ux7HAl1nFT6XkfDjAhUl/tOecgUlrgRY3IlZnYIyC0ssqWswYyaUxJ87XcxZzIrOuEJ4RDvBPttGgxWsLpZj9yqbE5yp/8U6VA5k1aE5QIWe1jYZtytPDXLZxpstQA+PgQ/WhbXBawkNIi3xzzlxhAqmnFCEEKoBnfLM2GcaQWxQYbjNNAntpQdlTxkRBLIVu14wB8qk/4bkWYktu6Zk8bTmq4tvzQ4uFkFIiAASXtVJhgUiHEnhMB61A6KCBIrsqx3nBUkEZUKqhvZSjarKk5BRUdE0JcCjXLN7WyagcG0tH4PjI1Ad8iA06p5RVNLMCj01FeK3P6xzgo7xWooxkKQ8WbN1fw9V2JJrkoNW81gIUk0HeifsNVBxcuSrLhJUQbgefudbKLBIxLixE/FNUBOdf1BNfEBfrBTTUZ+nI/mHb9aw/QU0B8Bz5gyyt2SH3WxavHzp94UjObhv1j88ysFAyTXfmDvqGsfgcloWOARs61lQtGheR/AkTUiuzBPCAF5UxOJ06mEXeXE1HCsw8PJIVJS0l1gAZ6legfMg3C9y5OhWBAVaoq5+ogJ2tADywnJ2jKvo670IdE6ZM/HTjPoTROwTRMQHzv8gpaddUKgC3kM/d5odeZ0rZyQeliFGadczqhDI2YEKk/E+CWUlt1rc+Z4qhAxsq2rSTf1SfYwPY7ai98uhV6y6zgS7QBLEaWE2h6DHDf6o0Ka9EKeKvoXh89sU2ow6Kcw+/yFrJZfsZxUf2UAx3UBL1DUgkd+CDvRQDyFBEh0tGkd0V9125SZYmHSp95R87uWJ40PqX0sWaxzV2UwwdtHmhe7ITEJ977aaYhxv7iASZV/BrG0uQuGzZYTXl/Ey/CVrtpBl8lo/18A2fylzAE+TzqLSXTDGIrM5nA6gNG6hn0DrrtID+QtQSntKky5mrVehpc4vi6+6AF6Hbfz+I5+peEQ7Euy8an2gKWgOUUtksr6wp4KrMiZbhRLgzSGSjNfDlD0rIJpvojmwLkfKg+/WNLzx3UfJAgVoZoocUeqYdle/UPqk086ktREJehAME3P7Q5eMmiI5/CWfpORoyK2Cq2/yQ3AG+0dVOKxKbHEPSDX0Qy2t2yn2oZXZclWJw8o9vGrBobbXbnMDcITN8p3LR/4YGz142wn3Fht8c4+j8FKGM1g9hjL4c3a0R9I7vGAcf+NGaUIKzXzVoQQ6Bm2XXeSHlg6d/O4JPYR8asmC5+4dxuoes8YUhIt/UMWMLhAzkoQf6cG+LzFQ6bToxnResqdJuJGykaZt2jhmaerSdFRJ1+2kvQJ+qjWXdD3aAOqB+fnEtFlssLaJEcBqnO1Vv9KjWhPaG2AGEEozHBYo8P3DhmmpulmU6fvXWHNctVBqgRCjadIyV7Iiicv29uoa62oYmbTQ21VU9e1kfcf53pW3pDjAnPI9rD8KG7mGOyxMMwyzF/KXKuzFvpKkMRhIh5tbq5HHRqRWcrVOinYqbe7y0hU3eGeAU1E8xpzAc3xHzUfuUhF2ZJJvdJ2iiWe/tOG0wCkIRE6JMp9WODu76cW4r0cnRl+afRrjxcSa/JxoNp1jnNjj5x7VxEaXIhxVfe2o02NRouod3pwfpKpEdsR1aONiD3UCpxK9CwWmy1+Jw5bwl5nBv3dmON+HeYDSzg6oLkhNXHwqTgcvi9IL5mEO6ysuMuZcYDW+jpiO3cMKuTFa6RmIudtiiYgR6i9EATldcI6gM9qETVDAf8/6+uHeGh4mnXQPilWQk5vCICzcbOjD30pieELH5pmBGi1jqufts7zLapHq4BCcRi+ofGPQyi067v/qJ2BYrjFaK+/DlMVWctceovb091msXr2IwWFWnHUO3yvm/lAdz1ldEhvvfr2+oYtcKtRB6ARypqJX2Bn5BQ7zCQdhdzGucGzu9Tx4QliGfv3Hb8tWFDJ9IuD7lSGm7UQGUQUlPQXSQAggJ3nt8Fr+zBTZx8ywTMeEit4tuio+9dMWv4rwnAWOxAN7lvRu7x1BWUZULW7hZthGuuCSke97c8nDK4UuK57Um7C6gz6Sfnrj9SFv14ydZmJub0X3CFhEuPWpofjbvxJU2lrBdXQT4hUf5zaXf+hx5dlZha+XDJ1cxB5/O/kRecCEsoklKCI8u361tiD5/Qz857+f2UbsKDS7pJ2WHzcod0YHgkpIvj8ooMEzOKm6POXtVf7HyHn6gLIEO6OJq/+8kSf8CYRrc0Hg5jpYAAAAASUVORK5CYII=');}
		  .menu-text{clear: both;display: block;font-size: 12px;font-weight: bold;margin: 10px 0;padding: 0;color: #444e52;}
		  #footerDiv{position:fixed;text-align:center;width:110px;bottom:0;background-image:url(data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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)}
          .pointer_image:hover{cursor:pointer}
          #divMain{position:absolute;background-image:url(data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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);right:0;left:110px;display:block;min-width:1085px;padding-top:20px;padding-bottom:20px}
          .tdTableBlock{width:1025px;margin-left:auto;margin-right:auto;overflow:hidden;padding:0 30px}
          table.tableRight,table.middleTable{font-size:12px;line-height:17px}
          table.middleTable{display:inline;float:left;margin-left:50px}
          #tableSurm{width:100%;background-color:#0094bb;color:#fff;border-radius:20px}
          #tableSurm td{border:4px solid #f2f2f2;font-size:16px;height:44px;vertical-align:middle;padding-left:15px;padding-right:30px}
          p.text_content{margin-top:20px;margin-bottom:20px}
          .openable{background-color:#f2f2f2;padding-top:15px;padding-bottom:15px;font-size:12px;line-height:15px}
          .nonselectable{-webkit-touch-callout:none;-webkit-user-select:none;-khtml-user-select:none;-moz-user-select:none;-ms-user-select:none}
          label{display:inline}
          input[type=checkbox]{margin-top:10px}
          .regular-checkbox{display:none;margin-top:10px}
          .regular-checkbox + label{background-color:#fafafa;border:1px solid #cacece;box-shadow:0 1px 2px rgba(0,0,0,0.05), inset 0 0 10px 0 rgba(0,0,0,0.05);border-radius:3px;display:inline-block;position:relative;padding:9px}
          .regular-checkbox + label:active,.regular-checkbox:checked + label:active{box-shadow:0 1px 2px rgba(0,0,0,0.05), inset 0 1px 3px rgba(0,0,0,0.1)}
          .regular-checkbox:checked + label{background-color:#e9ecee;border:1px solid #adb8c0;box-shadow:0 1px 2px rgba(0,0,0,0.05), inset 0 15px 10px 12px rgba(0,0,0,0.05), inset 15px 10px 12px rgba(255,255,255,0.1);color:#99a1a7}
          .regular-checkbox:checked + label:after{content:'\2714';font-size:14px;position:absolute;top:0;left:3px;color:#0094bb}
          div#analysis_container{position:relative}
          div#analysis_table_container{width:698px;overflow:auto;margin-left:327px}
          #analysis_table td:nth-child(1){position:absolute;width:21px;left:0;height:25px;padding-top:11px;background-color:#f7f7f7}
          #analysis_table tr:nth-child(1) td{background-color:#f7f7f7}
          #analysis_table th:nth-child(1){position:absolute;display:table-cell;width:31px;left:0;top:auto;padding-top:10px;background-color:#f2f2f2}
          #analysis_table td:nth-child(2){position:absolute;width:172px;left:42px;top:auto}
          #analysis_table th:nth-child(2){position:absolute;display:table-cell;width:182px;left:42px}
          #analysis_table td:nth-child(3){position:absolute;width:72px;left:235px;top:auto}
          #analysis_table th:nth-child(3){position:absolute;width:82px;left:235px}
          #analysis_table td:nth-child(4){display:none;position:absolute;width:152px;left:328px}
          #analysis_table th:nth-child(4){display:none;position:absolute;width:162px;left:328px}
          .abnormal_analysis_value{color:#FF4B4B;font-weight:bolder}
          div.divOnLeft{width:410px;float:left;line-height:150%}
          .biggerText{font-size:130%}
          .shrinkedSize{clear:both;float:none;margin-bottom:40px}
          .shrinkedSize h2{font-size:12px}
          .grayColor{color:#cdcdcd}
          .shrinkedSize h2.textMediumSize{font-size:16px}
          .shrinkedSize h2.textBiggerSize{font-size:24px}
          .alignedToRight{text-align:right;display:block}
          .visible{display:visible}
          #print_select{position:fixed;left:15%;top:20%;z-index:1;background-color:rgba(255,255,255,1);height:300px;width:300px;border:1px solid #d5d9dc;border-top-color:#d5d9dc;border-top-style:solid;text-align:left;border-width:1px 10px 10px}
          #print_table{width:100%;background-color:#f2f2f2;color:#000;border-radius:20px}
          #print_table td{border:4px solid #0094bb;font-size:13px;height:44px;vertical-align:middle;padding-left:15px;padding-right:30px}
          #print_table th{color:#fff;border:4px solid #0094bb;background-color:#0094bb;font-size:16px;height:44px;vertical-align:middle;padding-left:15px;padding-right:30px}
          .sample{overflow:auto}
          a,a:visited,.blueColor,#diagnoos .subHeader{color:#0094bb}
          .middleAligned,.tableWholePage th.middleAligned,.centerAlign,#analysis_table td,#analysis_table th:nth-child(n + 5),.cell-text-align-center{text-align:center}
          .div_show_only_in_print,.show_table_row_in_print,.show_in_print,.show_cell_only_in_print,.show_text_in_print,.hidden{display:none}
          table.tableRight,.floatedToRight{float:right}
		  .description-text{
				font-size: 16px;
			}
			.show_cell_only_in_print{
				text-align: left !important;
			}
			
			.text_left{
				text-align: left !important;
			}
			.ehk-table-container{
				padding: 0 !important;
			}	
			.radiology-ehk-table{
				margin: 0;
			}
			table.radiology-ehk-table tbody tr td{
				text-align: left !important;
				width: auto !important;
			}
			table.radiology-ehk-table tr td{
				border-left: none;
				border-right: none;
			}
			table.radiology-ehk-table tr:first-child td{
				border-top: none;
			}
			table.radiology-ehk-table tr:last-child td{
				border-bottom: none;
			}				
        </style>
				<style type="text/css" media="print">
          @page{size:auto}
          *{background-color:#none}
          hr{width:1024px;margin:20px auto}
          .show_in_print{display:block}
          #divMain{position:absolute;/*height:100%;*/right:0;left:0;display:block!important;background-image:none}
          div#analysis_table_container{width:auto!important;margin-left:0!important}
          #analysis_table td:nth-child(1),#analysis_table th:nth-child(1){position:static;display:none!important}
          #analysis_table td:nth-child(4),#analysis_table th:nth-child(4){position:static;display:table-cell!important}
          #analysis_table td,#analysis_table th,#analysis_table tr{position:static;display:none}
          .div_show_only_in_print{display:block!important}
          .tdTableBlock{page-break-inside:avoid!important}
          .tdTableBlock:last-child{page-break-inside:avoid!important;padding-top:0}
          .shrinkedSize{clear:both;float:none;margin-bottom:0}
          .with_top_margin{margin-top:15px}
          .show_text_in_print{display:inline}
          .show_cell_only_in_print,.show_col_in_print{display:table-cell!important}
          #side_bar,.hide_in_print,#analysis_table tr:nth-child(1){display:none!important}
          #analysis_table td:nth-child(2),#analysis_table th:nth-child(2),#analysis_table td:nth-child(3),#analysis_table th:nth-child(3){position:static}
          .show_row_in_print,.show_table_row_in_print{display:table-row!important}
        </style>
			</head>
			<body>
				<div id="wholeWrapper">
					<xsl:call-template name="Print"/>
					<div id="divMain">
						<xsl:call-template name="PrintPäis"/>
						<xsl:call-template name="Päis"/>
						<xsl:call-template name="LõplikKliinilineDiagnoos"/>
						<xsl:call-template name="KliinilineDiagnoos"/>
						<xsl:call-template name="PatomorfoloogilineDiagnoos"/>
						<xsl:call-template name="Otsus"/>
						<xsl:call-template name="Uuringud"/>
						<xsl:call-template name="RadioloogiaUuringud"/>
						<xsl:call-template name="PatoloogiaUuringud"/>
						<xsl:choose>
							<xsl:when test="urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.64.1.1' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.64.1.2'">
								<xsl:call-template name="AnalüüsidVana"/>
							</xsl:when>
							<xsl:otherwise>
								<xsl:call-template name="LaboratoorsedUuringud"/>
							</xsl:otherwise>
						</xsl:choose>
						<xsl:call-template name="Märkused"/>
						<xsl:call-template name="Raviarst"/>
						<xsl:call-template name="DokumendiAndmed"/>
					</div>
				</div>
			</body>
		</html>
	</xsl:template>
	<xsl:template name="Print">
		<div id="side_bar" class="hide_in_print">
			<div id="menu-list-container">
				<ul id="menu">
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DEC']">
						<li>
							<a href="#part_otsus">
								<div class="icon-container"></div>
								<span class="menu-text">Otsus</span>
							</a>
						</li>
					</xsl:for-each>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
						<li>
							<a href="#part_uuringud">
								<div class="icon-container"></div>
								<span class="menu-text">Uuringud</span>
							</a>
						</li>
					</xsl:for-each>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
						<li>
							<a href="#part_radioloogiauuringud">
								<div class="icon-container"></div>
								<span class="menu-text">Radioloogilised uuringud</span>
							</a>
						</li>
					</xsl:for-each>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
						<li>
							<a href="#part_patoloogiauuringud">
								<div class="icon-container"></div>
								<span class="menu-text">Patoloogia uuringud</span>
							</a>
						</li>
					</xsl:for-each>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
						<li>
							<a href="#part_analyysid">
								<div class="icon-container"></div>
								<span class="menu-text">Laboratoosed uuringud</span>
							</a>
						</li>
					</xsl:for-each>
					<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INFO']">
						<li>
							<a href="#part_markused">
								<div class="icon-container"></div>
								<span class="menu-text">Märkused</span>
							</a>
						</li>
					</xsl:for-each>
				</ul>
			</div>
			<div id="footerDiv" class="hide_in_print">
				<img class="pointer_image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi" onclick="print()"/>
				<span class="menu-text">Print</span>
				<img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADEAAAAwCAYAAAC4wJK5AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5NDE0ODVDNTYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5NDE0ODVDNDYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz7yxjumAAAJdklEQVR42txaeVCU5xl/v2PvC3ZBYLlZIeDKqYAIClpvAh5FFG+MqWfGGKNlWgiJxqppJp2kTprOtP0j08OS6Kitk/wRko621TStjWY8k8okYyV4cInswe5+/b240oX9dt3DdaZ9Z575lu97j+f3vc/7PM/v+WAEQSD/640Pd4LJ5dPphYUUQ2ZAiiA5kCRIlEfXXsgNyCXIOUg7vf79L6dc4erAhLMTAJCJyybCMA08zyfwEgnheJ5wHEdYlsNtZqQvXcflchKnA+J0kCH7EL124sFv8PgdgPnXEwUB5bNw2cNyXL1MrmCkMhmUZoOex+VyEbvNRmxWi+ByOttwqxVgrkYUBJSX4fISz0t2yxQKnioflhlgp+LGxZLYmBhiGbTc/OqrL8/39PRsA5DrETkT1HQYlj0qVygmyhXKkBXXR0eT9NQUkjXeRLKzMoUJ2U99E6XTfY1H/ZDBiB1sAJjJS/jjSrVGzXGh+YK0lGSSCplVVdVdMqnwHMzvM9z+FPJnyN2IeicAqJXIZEdUag3veVCDevNpKaRuYU3H5MJCqvgvIR9h3mGvBNOJrIvFQtNlcvlR7AAXyuTZmZkkL9c8sG7F8jMSiWQv5jv9ROMEFkyH5/mjUq0OGgAUJlmmDLJ08cIr5VNK38MtCmAoUsFO1DthQV6hVP5DplDmBWtCSqWCpCYnu7Zv+t55U0b6LszV7qOrGjIFMgEyzh0wByAdkL8FEzdEdwIBq0kilQUNQKNWk0RjgrNpx/ZzxoT4VQBwTaQbjeItmHsLJ5HIHwRG9r8B0ekkDoeDvsijuNUIMP1B7wQGJ6k0mutSmVwSDAAZYkZKotHRvPvFzwFgMea5IdKtHC+oDXMbcdaIv5dkt9uI3Wo9NWS3zwQQp7+1vcKs0ZjwLHYhKABUmSRjgmv7lk2X/QCok0ilf1JrdUbEGvKoXZZKZQTmPB1jah61vheInOycsmDN6KnM8aRm3tyvcW3wAaAGb74NAPhg0hPqINLSUrcEDcKck90bDIAko5FE6bR3qufN+QEAXBTpYoaXew9umgnF8yCRzAsaxKKa6vdpLhPYAhjOENuOrZtp8DosdlTg5Y4rVKqQkyxYhSZoEFqN5tjGxrV3Alkgy2QSFi6Y34WovFnUHKTSVkR7UyiRfsSVRemEoEFQx1BZMfWZlfV1j/RGg5b792sXzHsJuyBmgqk4B7tCzbUetvhxcT0Bg6ARGhLt/vPEupUNry777mKfA5MTja7VDcv/DZN6V/QNRkcd4CXSsJljrjnnXMAgdDrdW2qNptXjWcuGNasOPrfxWcJzozMPsDhis9ksVRXlzwO42HYnOJxCfThmRFumyURq5s97J2AQ8CCzYmNjlkEptcfzJpjL1p8c2OdITU7yTKuF6rmzb+Pnh2KTwjHswHlgwwGgRCx5Ydvmi9jpD8XIGWSOFwinIMgEgdFj8J4xY94GeSl/+40fX8bOELVKRfr7+m1VFRUHfXoUjnsmHAA6nZb8qLV5cHxGOj2YXjsNRtlsMBje9Eo7ZtUuEehvfZS2s+N6xxKE+rNjzzLkefRp6uvrvw2vUUCZmLva4dnidNH6b1kupOydVJRNIVs2rL8bG2OgkfqMyC6YE5OSP+ofuBf/yckTzKgEkNovlbvdvQnRev3P0HkhgHzjMd4GOYg+rwGA3heVLCrIL+m4cTMoxWMNBjKlZDKZP3sWzkEGTfyeg9wUARCjVqt/Z7Pbx4Hne2ex9LDS7JGWXJwOR4FSpfwtBq0GkI4xcwn+6OTWTRuH6I5arFZitSGJs9sxrxOBkRlxzQokf1TArYleH01jE01V/gD5hbsmJUYPYjH2iFqnzbFa7azco0gxAsIQHS103b7NuFNx4hKEcqWKtGFwE4C0B/pW83MnUt78HTdfoBUFBY17tELj7jLo5g1UbkE6H8WxocNEnINfaXRRRVaLjWOQKeAFCN4g9NFWgFB4Jl8OjFdpuF9jElrgagEYSwCcnAanjwMF7Y9jYy4pLt+HCS1leUmuA1yDcSeQ0NfmBSI+Lu7OpavXkkfFAwBxudh4hUq902a1VLjB/BwL2yNZW8U6dAcb4RzqtFptCTynklqHZ0tMSLjlBSIlKfECDcQiWSSh+T8v4Uu1anV8b28vLWydjIDisW4zrATbK5QrlQUMy8nw6hFsvUNOQnzceS8QJZOK3n/3cFs1LS2K8lh4g5gYQwzIf6oPPbSQFyA0eaQm1Q3pcv/NevShkuKmqXGUSdIXi11PQ2ZggtnwHM8RmnP5ivg0e64oKz3qBSJzvOlE3kSz8PmFL3zmCk6nizHo9V+KPcvIyJj8bdetFqfLyQouAXzZBVOkZ08Ygi72BxyaKKEYM1xsZqlLZ4cVGhaO9SpC+3YeZiE9Le2YWKGge2pJ8SWAMPsG4WRzzeYr4hW+lOKe/nte+w53K3F7JxJuLvWwlRUXX3R/KvBOxWfPqHyNVuz8cZSkRGOn2AOVSmn0xb8fyuNoMQb9sJ4++QRc2eEltU/3+ynFU00cYs8Q0HTkCbRF1Qv6oOfv/ZEiOwj/K8b4eB8VCKlPlgUb10QaAOXzSM1pgmr3y+yUSsWhzRsab4rXgob88W1JpEFsXL/2BtUvIHo6pXjymsU11d47IZMKNAkTrRqybEQBwMwJ9Fo3dhd8gaCtff3qlYcmTsgZrSjDuLKyMqf5KK04IwUg1zyBNK5a8VPy4GMlCRQEQZa4s2X3zrNpqSkj9+4NDHByubxW/LxILI/LA41y3Vj/hzt3nIE+LwZT7RgxK7jbp/e3Nl95CORud4/s/qBlhljnSQX5l5HPPHYAB15uuWIw6GvFzCgQEMN6xxgMVW/s23u5MD93OINUyBV6nIuisR1nVlUeATe4/7gAFOXnEbouMoRKd+pCQgVBW5dGoy7b39ry8aplS8md7m5FXFz8qyIJ3KW62poL9NtcOI2mIGsallGO3U7XdXMOEi4I2vqQWc5Zu2L53tf37RnE4c6B0l62U1ZavGvm9GmdyDBDApCdlUkOvX7QtXp5/ctYby5dN6BSZwgf4ye5s1V60DrHFgrANbZ9cup08/GTH8RdvBLYd3VaVW+oW0KmlpZ8Sj+++KKojxPEWDMSY2uLwK13n/7r2bJ/XviCXL56jXTdukVA8EdqSjhrSP8LSdW0CgqCflXdDzkmVqKJOAg/jVLLenrmyYNvc2luvj3srcmDf1b5AEKr6Z+FsxDz//CvQv8RYAABFNo+OWGrzwAAAABJRU5ErkJggg==" alt="logo"/>
				<span class="menu-text">E-TERVIS</span>
			</div>
		</div>
	</xsl:template>
	<xsl:template name="PrintPäis">
		<div id="label_print_all" class="tdTableBlock div_show_only_in_print">
			<p>
				<b>Haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Saatekirja vastuse nr <xsl:value-of select="urn:id/@extension"/> v <xsl:value-of select="urn:versionNumber/@value"/>.
      </p>
			<hr/>
		</div>
	</xsl:template>
	<xsl:template name="Päis">
		<xsl:variable name="performer" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REF']/urn:entry/urn:act[urn:code/@code='REF']/urn:performer"/>
		<div class="tdTableBlock">
			<table class="tableRight">
				<tr>
					<td>
						<b>Saatekirja number: </b>
						<xsl:value-of select="urn:inFulfillmentOf/urn:order/urn:id/@extension"/>
					</td>
				</tr>
				<tr>
					<td>
						<b>Saatekirja tüüp: </b>
						<xsl:value-of select="urn:inFulfillmentOf/urn:order/urn:code/@displayName"/>
					</td>
				</tr>
				<xsl:for-each select="$performer/urn:assignedEntity/urn:assignedPerson/urn:name">
					<tr>
						<td>
							<b>Suunaja: </b>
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
				<xsl:for-each select="$performer/urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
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
				<xsl:for-each select="$performer/urn:assignedEntity/urn:representedOrganization/urn:telecom[starts-with(@value, 'tel:')]">
					<tr class="show_table_row_in_print">
						<td>
							<b>Telefon: </b>
							<span>
								<xsl:value-of select="substring-after(@value, 'tel:')"/>
							</span>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$performer/urn:assignedEntity/urn:representedOrganization/urn:telecom[starts-with(@value, 'mailto:')]">
					<tr class="show_table_row_in_print">
						<td>
							<b>Email: </b>
							<a>
								<xsl:attribute name="href"><xsl:value-of select="@value"/></xsl:attribute>
								<xsl:value-of select="substring-after(@value, 'mailto:')"/>
							</a>
						</td>
					</tr>
				</xsl:for-each>
				<xsl:for-each select="$performer/urn:assignedEntity/urn:representedOrganization/urn:name">
					<tr class="show_table_row_in_print">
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
				<xsl:for-each select="$performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf">
					<tr class="show_table_row_in_print">
						<td>
							<b>Osakond: </b>
							<xsl:for-each select="$performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf">
								<xsl:value-of select="urn:wholeOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:name"/>
							</xsl:for-each>
						</td>
					</tr>
				</xsl:for-each>
			</table>
			<h1>
				<xsl:call-template name="Nimi">
					<xsl:with-param name="nimi" select="urn:recordTarget/urn:patientRole/urn:patient/urn:name"/>
				</xsl:call-template>
			</h1>
			<h2 class="spanCode">
				<xsl:value-of select="urn:recordTarget/urn:patientRole/urn:id[@root='1.3.6.1.4.1.28284.6.2.2.1']/@extension"/>
			</h2>
			<br/>
			<xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient">
				<table style="font-size: 12px;line-height: 17px;">
					<xsl:for-each select="urn:administrativeGenderCode">
						<tr>
							<td>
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
				</table>
			</xsl:for-each>
			<a id="show-all-hidden-link" class="floatedToRight hide_in_print" href="javascript:show_all_hidden_data()">
				<b status_text="Näita kõiki andmed;Tagasi lühivaatesse">Näita kõiki andmed</b>
			</a>
		</div>
	</xsl:template>
	<xsl:template name="LõplikKliinilineDiagnoos">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='DGN']">
			<div id="div[1]" class="tdTableBlock selectable">
				<a id="part_diagnoos" class="bookmarklink"/>
				<hr/>
				<h2 class="no-bottom-margin">Lõplik kliiniline diagnoos</h2>
				<table class="tableWholePage" id="diagnoos">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']">
						<tr class="subHeader">
							<td colspan="3">Põhihaigus</td>
						</tr>
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Statistiline liik</th>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN']/urn:value">
							<tr>
								<td>
									<xsl:value-of select="urn:originalText"/>
								</td>
								<td>
									<b>
										<xsl:value-of select="@code"/>
										<xsl:text> </xsl:text>
									</b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
								<td class="centerAlign">
									<b>
										<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
									</b>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:if>
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']">
						<tr class="subHeader">
							<td colspan="3">Põhihaiguse tüsistused</td>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']/urn:value">
							<tr>
								<td>
									<xsl:value-of select="urn:originalText"/>
								</td>
								<td>
									<b>
										<xsl:value-of select="@code"/>
										<xsl:text> </xsl:text>
									</b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
								<td class="boldText centerAlign"/>
							</tr>
						</xsl:for-each>
					</xsl:if>
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']">
						<tr class="subHeader">
							<td colspan="3">Kaasuvad haigused</td>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value">
							<tr>
								<td>
									<xsl:value-of select="urn:originalText"/>
								</td>
								<td>
									<b>
										<xsl:value-of select="@code"/>
										<xsl:text> </xsl:text>
									</b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
								<td class="centerAlign">
									<b>
										<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
									</b>
								</td>
							</tr>
						</xsl:for-each>
					</xsl:if>
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']">
						<tr class="subHeader">
							<td colspan="3">Välispõhjus</td>
						</tr>
						<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']/urn:value">
							<tr id="row_valispohjused">
								<td/>
								<td>
									<b>
										<xsl:value-of select="@code"/>
										<xsl:text> </xsl:text>
									</b>
									<span>
										<xsl:value-of select="@displayName"/>
									</span>
								</td>
								<td/>
							</tr>
						</xsl:for-each>
					</xsl:if>
				</table>
				<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
					<xsl:variable name="showKliinilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
					<xsl:variable name="showKliinilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/>
					<xsl:variable name="showPatoloogilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
					<xsl:variable name="showPatoloogilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/>
					<table class="tableWholePage" id="diagnoos">
						<tr class="subHeader">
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
								<td class="middleAligned">
									<xsl:value-of select="urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/>
								</td>
							</tr>
						</xsl:for-each>
					</table>
				</xsl:if>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="KliinilineDiagnoos">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='CLIN_DGN']">
			<div id="div[1]" class="tdTableBlock">
				<hr/>
				<h2>Kliiniline diagnoos</h2>
				<table class="tableWholePage" id="diagnoos">
					<xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='CLIN']">
						<tr>
							<th>Kliiniline diagnoos</th>
							<th>RHK-10 kood ja nimetus</th>
							<th>Statistiline liik</th>
						</tr>
					</xsl:if>
					<xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='CLIN']/urn:value">
						<tr>
							<td>
								<xsl:value-of select="urn:originalText"/>
							</td>
							<td>
								<b>
									<xsl:value-of select="@code"/>
									<xsl:text> </xsl:text>
								</b>
								<span>
									<xsl:value-of select="@displayName"/>
								</span>
							</td>
							<td class="centerAlign">
								<b>
									<xsl:value-of select="urn:qualifier/urn:value/@displayName"/>
								</b>
							</td>
						</tr>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
  <xsl:template name="PatomorfoloogilineDiagnoos">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section/urn:component/urn:section[urn:code/@code='PAT_DGN']">          
		<xsl:variable name="showPATKliinilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/>
         <xsl:variable name="showPATKliinilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/> 
         <xsl:variable name="showPATPatoloogilineTNM" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/>
         <xsl:variable name="showPATPatoloogilineStaadium" select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/> 
      <div id="div[1]" class="tdTableBlock">
        <hr/>
        <h2>Patomorfoloogiline diagnoos</h2>
        <table class="tableWholePage" id="diagnoos">
          <xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='PAT']">
            <tr>
              <th>SNOMED CT kood</th>
              <th>SNOMED CT nimetus</th>
            </tr>
          </xsl:if>
          <xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='PAT']/urn:value">
            <tr>
              <td><xsl:value-of select="@code"/></td>
              <td><xsl:value-of select="@displayName"/></td>
            </tr>
          </xsl:for-each>
        </table>
        <!-- pahaloomulise kasvaja tabel -->
        <table class="tableWholePage" id="diagnoos">
          <xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">

            <tr class="subHeader">
              <td colspan="3">Pahaloomulise kasvaja levik</td>
            </tr>
            <tr>
                <th>Paikmed</th>
              <xsl:if test="$showPATKliinilineTNM">   
              <th>Kliinilne TNM</th>
              </xsl:if>
               <xsl:if test="$showPATKliinilineStaadium">
              <th>Kliinilne staadium</th>
              </xsl:if>
              <xsl:if test="$showPATPatoloogilineTNM">
              <th>Patoloogiline TNM</th>
              </xsl:if>
               <xsl:if test="$showPATPatoloogilineStaadium"> 
              <th>Patoloogiline staadium</th>
              </xsl:if>
              <th>Diferentseerumisaste</th>
            </tr>
          </xsl:if>
          <xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
            <tr>
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.44.')]/@displayName"/></td>
                <xsl:if test="$showPATKliinilineTNM">
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/></td>
                </xsl:if>
                <xsl:if test="$showPATKliinilineStaadium">
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/></td>
                </xsl:if>
               <xsl:if test="$showPATPatoloogilineTNM">
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/></td>
               </xsl:if>
                <xsl:if test="$showPATPatoloogilineStaadium">
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/></td>
                </xsl:if>
                <td class="middleAligned"><xsl:value-of select="urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/></td>
              </tr>
          </xsl:for-each>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>
	<xsl:template name="Otsus">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DEC']/urn:text/urn:paragraph[@ID='DECSUM']/urn:content">
			<div id="div[12]" class="tdTableBlock">
				<a id="part_otsus" class="bookmarklink"/>
				<hr/>
				<a id="part_otsus" class="bookmarklink"/>
				<h2 class="mainheader">Otsus</h2>
				<p class="text_content">
					<xsl:value-of select="."/>
				</p>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Uuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
			<div id="div[6]" class="tdTableBlock">
				<a id="part_uuringud" class="bookmarklink"/>
				<hr/>
				<h2>Uuringud</h2>
				<table class="tableWholePage check-box-center table-with-list-link">
					<xsl:if test="urn:entry/urn:procedure">
						<tr class="rowTitle">
							<th>Kuupäev</th>
							<th>Uuring/ protseduur</th>
							<th class="show_cell_only_in_print">Alternatiivkood</th>
							<th>Tulemus</th>
							<th class="hide_in_print">
								<b>
									<a id="uuring-list-link" status_text="Vaata kirjeldust;Peida kirjeldus" style="cursor:pointer;text-decoration:underline;">Vaata kirjeldust</a>
								</b>
							</th>
						</tr>
					</xsl:if>
					<xsl:for-each select="urn:entry">
						<xsl:variable name="index" select="position()"/>
						<xsl:for-each select="urn:procedure">
							<tr class="inforow">
								<td>
									<xsl:call-template name="Kuupäev">
										<xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
									</xsl:call-template>
								</td>
								<td>
									<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.6.')]">
										<span class="show_text_in_print">
											<xsl:value-of select="@code"/> - </span>
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td class="show_cell_only_in_print">
									<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.6.')]/urn:translation">
										<xsl:value-of select="@code"/> - <xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td>
									<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']/urn:value">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td class="hide_in_print">
									<input id="check_uuring_{$index}" type="checkbox" class="regular-checkbox opening-checkbox"/>
									<label for="check_uuring_{$index}" class="nonselectable"/>
								</td>
							</tr>
							<tr class="trOpen">
								<td colspan="5">
									<div id="div_uuring_{$index}" class="div_show_only_in_print openable">
										<p class="description-text">
											<xsl:value-of select="urn:text"/>
										</p>
										<br/>
										<xsl:for-each select="urn:performer/urn:assignedEntity">
											<p>
												<xsl:for-each select="urn:assignedPerson/urn:name">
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
												</xsl:for-each>
												<br/>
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
	<xsl:template name="RadioloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
			<div id="div[12]" class="tdTableBlock">
				<a id="part_radioloogiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Radioloogilised uuringud</h2>
				<table class="tableWholePage check-box-center table-with-list-link">
					<tr class="rowTitle">
						<th>Kuupäev</th>
						<th>Uuring EHK järgi</th>
						<th class="show_cell_only_in_print">Radioloogiline uuring</th>
						<th>Uuringu paige</th>
						<th>Tulemus</th>
						<th class="hide_in_print">
							<b>
								<a id="radioloogiaulesvote-list-link" status_text="Vaata ülesvõtte andmeid;Peida ülesvõtte andmed" style="cursor:pointer;text-decoration:underline;">Vaata ülesvõtte andmeid</a>
							</b>
						</th>
						<th class="hide_in_print">
							<b>
								<a id="radioloogiauuring-list-link" status_text="Vaata kirjeldust;Peida kirjeldus" style="cursor:pointer;text-decoration:underline;">Vaata kirjeldust</a>
							</b>
						</th>
					</tr>
					<xsl:for-each select="urn:entry">
						<xsl:variable name="index" select="position()"/>
						<xsl:for-each select="urn:observation">						
							<tr class="inforow">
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
								<td class="show_cell_only_in_print">
									<xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]/urn:translation">
										<span class="show_text_in_print">
											<xsl:value-of select="@code"/>
											<xsl:text> - </xsl:text>
										</span>
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td>
								<xsl:for-each select="urn:targetSiteCode[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.80.')]">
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
											<br/>
										</xsl:if>									
									</xsl:for-each>
								</td>
								<td>
									<xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td class="hide_in_print cell-text-align-center">
									<input id="check_radioloogiaulesvote_{$index}" type="checkbox" class="regular-checkbox opening-checkbox"/>
									<label for="check_radioloogiaulesvote_{$index}" class="nonselectable"/>
								</td>
								<td class="hide_in_print">
									<input id="check_radioloogiauuring_{$index}" type="checkbox" class="regular-checkbox opening-checkbox"/>
									<label for="check_radioloogiauuring_{$index}" class="nonselectable"/>
								</td>
							</tr>						
							<tr class="trOpen">
								<td colspan="7">
									<div id="div_radioloogiauuring_{$index}" class="div_show_only_in_print openable">
										<xsl:for-each select="urn:entryRelationship[urn:observation/urn:code/@code='PROC']">
											<xsl:if test="position() > 1">
												<br/>
												<br/>
											</xsl:if>
											<xsl:for-each select="urn:observation">
												<xsl:for-each select="urn:text">
													<p class="description-text">
														<xsl:value-of select="."/>
													</p>
													<br/>
												</xsl:for-each>
												<xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
													<p>
														<b>Tulemus: </b>
														<xsl:value-of select="@displayName"/>
														<br/>
													</p>
													<br/>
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
							<tr class="trOpen">
								<td colspan="7">
									<div id="div_radioloogiaulesvote_{$index}" class="div_show_only_in_print openable">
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
										<br/>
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
											<xsl:if test="urn:author/urn:assignedAuthor/urn:id">
												<b>Seadme number: </b>
												<xsl:for-each select="urn:author/urn:assignedAuthor/urn:id">
													<xsl:if test="position() > 1">
														<xsl:text>, </xsl:text>
													</xsl:if>
													<xsl:value-of select="@extension"/>
												</xsl:for-each>
												<br/>
											</xsl:if>
											<xsl:for-each select="urn:author/urn:assignedAuthor/urn:assignedAuthoringDevice/urn:manufacturerModelName">
												<b>Seadme tüüp: </b>
												<xsl:value-of select="."/>
												<br/>
											</xsl:for-each>
										</p>
										<br/>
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
	<xsl:template name="PatoloogiaUuringud">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
			<div id="div[6]" class="tdTableBlock">
				<a id="part_patoloogiauuringud" class="bookmarklink"/>
				<hr/>
				<h2>Patoloogia uuringud</h2>
				<table class="tableWholePage check-box-center table-with-list-link">
					<tr class="rowTitle">
						<th>Proovivõtmise kuupäev</th>
						<th>
						Uuring
						<span class="show_text_in_print"> LOINC järgi</span>
						</th>
						<th class="show_cell_only_in_print">Uuring EHK järgi</th>
						<th>Uuringu paige</th>
						<th>Proovinõu ID ja proovimaterjal</th>
						<th>Proovimaterjali adekvaatsus</th>
						<th>Tulemus</th>
						<th class="hide_in_print">
							<b>
								<a id="patoloogiauuring-list-link" status_text="Vaata kirjeldust;Peida kirjeldus" style="cursor:pointer;text-decoration:underline;">Vaata kirjeldust</a>
							</b>
						</th>
					</tr>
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
							<tr class="inforow">
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:productOf/ext:process">
										<xsl:call-template name="Kuupäev">
											<xsl:with-param name="kuupäev" select="ext:effectiveTime/@value"/>
										</xsl:call-template>
									</xsl:for-each>
								</td>
								<td rowspan="{$rows}">
									<xsl:for-each select="urn:code">
										<span class="show_text_in_print">
											<xsl:value-of select="@code"/>
											<xsl:text> - </xsl:text>
										</span>
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>

								<xsl:for-each select="urn:code/urn:translation[1]">
									<xsl:choose>
										<xsl:when test="position() = count(../urn:translation)">
											<td rowspan="{$rows}" class="show_cell_only_in_print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
												<xsl:value-of select="@displayName"/>
											</td>
										</xsl:when>
										<xsl:otherwise>
											<td class="show_cell_only_in_print">
												<xsl:value-of select="@code"/>
												<xsl:text> - </xsl:text>
												<xsl:value-of select="@displayName"/>
											</td>
										</xsl:otherwise>
									</xsl:choose>
								</xsl:for-each>								
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:productOf/ext:process/ext:targetSiteCode">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen">
										<xsl:value-of select="ext:id/@extension"/>
										<xsl:text> - </xsl:text>
										<xsl:value-of select="ext:specimenNatural/ext:code/@displayName"/>
									</xsl:for-each>
								</td>
								<td rowspan="{$rows}">
									<xsl:for-each select="ext:specimen/ext:subjectOf1/ext:specimenObservationEvent[ext:code/@code='SPECVALUE']/ext:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.271.')]">
										<xsl:value-of select="@displayName"/>
									</xsl:for-each>
								</td>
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
								<td rowspan="{$rows}" class="hide_in_print">
									<input id="check_patoloogiauuring_{$index}" type="checkbox" class="regular-checkbox opening-checkbox"/>
									<label for="check_patoloogiauuring_{$index}" class="nonselectable"/>
								</td>
							</tr>
							<xsl:choose>
								<xsl:when test="count(urn:value) &gt; count(urn:code/urn:translation)">
									<xsl:for-each select="urn:value">
										<xsl:variable name="position" select="position()"/>
										<xsl:if test="position() > 1">
											<tr class="inforow">
												<xsl:choose>
													<xsl:when test="position() &lt; count(../urn:code/urn:translation)">
														<td class="show_cell_only_in_print">											
															<xsl:value-of select="../urn:code/urn:translation[$position]/@code"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="../urn:code/urn:translation[$position]/@displayName"/>
														</td>
													</xsl:when>
													<xsl:when test="position() = count(../urn:code/urn:translation)">
														<xsl:variable name="lastCell">
															<xsl:value-of select="$rows - position() + 1"/>
														</xsl:variable>
														<td rowspan="{$lastCell}" class="show_cell_only_in_print">											
															<xsl:value-of select="../urn:code/urn:translation[$position]/@code"/>
															<xsl:text> - </xsl:text>
															<xsl:value-of select="../urn:code/urn:translation[$position]/@displayName"/>
														</td>
													</xsl:when>
													<xsl:otherwise>
														
													</xsl:otherwise>													
												</xsl:choose>
												<td>
													<xsl:value-of select="@displayName"/>
												</td>
											</tr>
										</xsl:if>
									</xsl:for-each>
								</xsl:when>
								<xsl:otherwise>
									<xsl:for-each select="urn:code/urn:translation">
										<xsl:variable name="position" select="position()"/>
										<xsl:if test="position() > 1">
											<tr class="inforow">
												<td class="show_cell_only_in_print">
													<xsl:value-of select="@code"/>
													<xsl:text> - </xsl:text>
													<xsl:value-of select="@displayName"/>
												</td>
												<xsl:choose>
													<xsl:when test="position() &lt; count(../../urn:value)">
														<td><xsl:value-of select="../../urn:value[$position]/@displayName"/></td>
													</xsl:when>
													<xsl:when test="position() = count(../../urn:value)">
														<xsl:variable name="lastCell">
															<xsl:value-of select="$rows - position() + 1"/>
														</xsl:variable>										
														<td rowspan="{$lastCell}"><xsl:value-of select="../../urn:value[$position]/@displayName"/></td>
													</xsl:when>
													<xsl:otherwise>
														
													</xsl:otherwise>													
												</xsl:choose>
												
											</tr>
										</xsl:if>
									</xsl:for-each>								
								</xsl:otherwise>
							</xsl:choose>
							<xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']">
								<tr class="trOpen">
									<td colspan="8">
										<div id="div_patoloogiauuring_{$index}" class="div_show_only_in_print openable">
											<xsl:for-each select="urn:text">
												<p class="description-text">
													<xsl:value-of select="."/>
												</p>
												<br/>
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
											<br/>
										</div>
									</td>
								</tr>
							</xsl:for-each>
						</xsl:for-each>
					</xsl:for-each>
				</table>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="AnalüüsidVana">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
			<div id="div[8]" class="tdTableBlock selectable block_analüüsid">
				<a id="part_analyysid" class="bookmarklink"/>
				<hr/>
				<a id="show-ref-link" class="floatedToRight hide_in_print" status_text="Näita Referentsväärtusi ja ühikuid;Peida referentsväärtused ja ühikud" style="cursor:pointer;text-decoration:underline;">
					<b>Näita Referentsväärtusi ja ühikuid</b>
				</a>
				<h2>Analüüsid</h2>
				<br/>
				<fieldset id="set1" style="border: 0px;">
					<!-- vajalik referentsvaartuse hoveriks -->
					<div id="analysis_container">
						<div id="analysis_table_container" class="sample">
							<table id="analysis_table" class="tableWholePage">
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
		<tr>
			<td title="Vali kõik kuupäevad printimiseks">
				<input id="check_analysis_all_col" type="checkbox" class="regular-checkbox"/>
				<label for="check_analysis_all_col" class="nonselectable"/>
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
						<input id="check_analysis_col_{position()}" type="checkbox" class="regular-checkbox"/>
						<label for="check_analysis_col_{position()}" class="nonselectable"/>
					</td>
				</xsl:if>
			</xsl:for-each>
		</tr>
		<!-- header -->
		<tr class="rowTitle">
			<th title="Vali kõik analüüsid printimiseks">
				<input id="check_analysis_all_row" type="checkbox" class="regular-checkbox"/>
				<label for="check_analysis_all_row" class="nonselectable"/>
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
						<input id="check_analysis_row_{position()}" type="checkbox" class="regular-checkbox"/>
						<label for="check_analysis_row_{position()}" class="nonselectable"/>
					</td>
					<td style="text-align:left;word-wrap:break-word;" title="{urn:code/@displayName}">
						<xsl:value-of select="$procedure/urn:code/@displayName"/>
					</td>
					<td style="text-align:left;word-wrap:break-word;">
						<xsl:choose>
							<xsl:when test="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName">
								<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@displayName"/>
							</xsl:when>
							<xsl:otherwise>
								<xsl:value-of select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:code/@code"/>
							</xsl:otherwise>
						</xsl:choose>
					</td>
					<td style="text-align:left;word-wrap:break-word;">
						<xsl:value-of select="$spec"/>
					</td>
					<xsl:for-each select="$allTimeNodeList">
						<xsl:variable name="time" select="."/>
						<xsl:variable name="position" select="position() - 1"/>
						<xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
							<td class="abnormal_analysis_value_välja_kommenteeritud" title="{$spec}">
								<xsl:value-of select="$param/urn:entryRelationship/urn:observation[urn:effectiveTime/@value = $time/@value]/urn:value"/>
							</td>
						</xsl:if>
					</xsl:for-each>
				</tr>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:template>
  <xsl:template name="LaboratoorsedUuringud">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
      <div id="div[7]" class="tdTableBlock">
        <a id="part_analyysid" class="bookmarklink"></a>
        <hr/>
        <h2>Laboratoorsed uuringud</h2>
        <br/>
        <table class="tableWholePage table-with-list-link" id="tableUuringud">
          <tr class="rowTitle">
            <th>
              Analüüs
              <span class="show_text_in_print"> LOINC järgi</span>
            </th>
            <th class="show_cell_only_in_print">Analüüs EHK järgi</th>
            <th>
              Parameeter
              <span class="show_text_in_print"> LOINC järgi</span>
            </th>
            <th>Referentsväärtus/ otsustuspiirid ja ühik</th>
            <th>Proovivõtmise aeg</th>
            <th>Tulemus</th>
            <th>Tulemuse tõlgendus</th>
            <th class="hide_in_print">
              <b>
                <a id="analys-list-link" status_text="Kuva proovimaterjalid;Peida proovimaterjalid" style="cursor:pointer;text-decoration:underline;">Kuva proovimaterjalid</a>
              </b>
            </th>
          </tr>
          <xsl:for-each select="urn:entry/urn:procedure[urn:entryRelationship/urn:observation/urn:entryRelationship/urn:observation/urn:value]">
			<tr class="inforow">
            <!-- Analüüs -->
              <td rowspan="{count(urn:entryRelationship)}">
                <xsl:for-each select="urn:code">
                  <span class="show_text_in_print"><xsl:value-of select="@code"/> - </span><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
            <!-- Analüüs EHK järgi -->
              <td rowspan="{count(urn:entryRelationship)}" class="show_cell_only_in_print">
                <xsl:for-each select="urn:code/urn:translation">
                  <xsl:value-of select="@code"/><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
            <!-- Parameeter -->
              <td>
                <xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:code[not(@code='ANA')]">
                  <span class="show_text_in_print"><xsl:value-of select="@code"/> - </span><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
            <!-- Referentsväärtus/otsustuspiirid ja ühik -->
              <td>
                <xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:referenceRange/urn:observationRange/urn:value">
                  <xsl:if test="../urn:text"><xsl:value-of select="../urn:text"/><br/></xsl:if>
                  <xsl:call-template name="Referents">
                    <xsl:with-param name="ref" select="."/>
                  </xsl:call-template>  
                </xsl:for-each>
              </td>
            <!-- Proovivõtmise aeg -->
              <td>
                <xsl:for-each select="urn:effectiveTime">
                  <xsl:call-template name="Kuupäev">
                    <xsl:with-param name="kuupäev" select="@value"/>
                  </xsl:call-template>
                </xsl:for-each>
              </td>
              <xsl:variable name="abnormalTulem">
                <xsl:call-template name="LaboriVäärtusNormistVäljas">
                  <xsl:with-param name="andmed" select="urn:entryRelationship[1]/urn:observation/urn:entryRelationship/urn:observation/urn:value"/>
                </xsl:call-template>
              </xsl:variable>
            <!-- Tulemus -->
              <td class="{$abnormalTulem}">
                <xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:entryRelationship/urn:observation/urn:value">
                  <xsl:call-template name="LaboriVäärtus">
                    <xsl:with-param name="andmed" select="."/>
                     <xsl:with-param name="kuva" select="'true'"/>
                  </xsl:call-template>
                </xsl:for-each>
              </td>
            <!-- Tulemuse tõlgendamine -->
              <td>
                <xsl:for-each select="urn:entryRelationship[1]/urn:observation/urn:entryRelationship/urn:observation/urn:interpretationCode/urn:originalText">
                  <xsl:value-of select="."/>
                </xsl:for-each>
              </td>
            <!-- Checkbox box -->
              <td rowspan="{count(urn:entryRelationship)}" class="hide_in_print centerAlign">
                <input id="check_analys_{position()}"  type="checkbox" class="regular-checkbox" />
                <label for="check_analys_{position()}" class="nonselectable"></label>
              </td>
            </tr>
            <xsl:for-each select="urn:entryRelationship">
              <xsl:if test="position() > 1">
                <tr class="inforow">
                  <td>
                    <xsl:for-each select="urn:observation/urn:code[not(@code='ANA')]">
                      <span class="show_text_in_print"><xsl:value-of select="@code"/> - </span><xsl:value-of select="@displayName"/>
                    </xsl:for-each>
                  </td>
                  <td>
                    <xsl:for-each select="urn:observation/urn:referenceRange/urn:observationRange/urn:value">
                      <xsl:call-template name="Referents">
                        <xsl:with-param name="ref" select="."/>
                      </xsl:call-template>
                    </xsl:for-each>
                  </td>
                  <td>
                    <xsl:for-each select="../urn:effectiveTime">
                      <xsl:call-template name="Kuupäev">
                        <xsl:with-param name="kuupäev" select="@value"/>
                      </xsl:call-template>
                    </xsl:for-each>
                  </td>
                  <xsl:variable name="abnormal">
                    <xsl:call-template name="LaboriVäärtusNormistVäljas">
                      <xsl:with-param name="andmed" select="urn:observation/urn:entryRelationship/urn:observation/urn:value"/>
                    </xsl:call-template>
                  </xsl:variable>
                  <td class="{$abnormal}">
                    <xsl:for-each select="urn:observation/urn:entryRelationship/urn:observation/urn:value">
                      <xsl:call-template name="LaboriVäärtus">
                        <xsl:with-param name="andmed" select="."/>
                        <xsl:with-param name="kuva" select="'true'"/>
                      </xsl:call-template>
                    </xsl:for-each>
                  </td>
                  <td>
                    <xsl:for-each select="urn:observation/urn:entryRelationship/urn:observation/urn:interpretationCode/urn:originalText">
                      <xsl:value-of select="."/>
                    </xsl:for-each>
                  </td>
                </tr>
              </xsl:if>
            </xsl:for-each>
            <tr class="trOpen">
              <td colspan="8">
                <div id="div_analys_{position()}" class="div_show_only_in_print openable">
                  <xsl:for-each select="ext:specimen">
                    <p>
                      <b>Proovinõu ID ja materjal: </b><xsl:value-of select="ext:id/@extension"/><xsl:text> - </xsl:text><xsl:value-of select="ext:specimenNatural/ext:code/@displayName"/>
                      <xsl:for-each select="ext:specimenNatural/ext:desc">
                        <br/><b>Proovinõu märkused: </b><xsl:value-of select="."/>
                      </xsl:for-each>
                      <xsl:for-each select="ext:productOf/ext:process/ext:targetSiteCode">
                        <br/><b>Uuringu paige: </b><xsl:value-of select="@displayName"/>
                      </xsl:for-each>
                    </p>
                    <br/>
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
                            <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
                          </xsl:for-each>
                        </span>
                        <br/>
                      </xsl:for-each>
                      <xsl:for-each select="urn:assignedEntity/urn:representedOrganization/urn:name">
                        <b>Tervishoiuasutus: </b>
                        <span>
                          <xsl:value-of select="."/>
                          <xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
                            <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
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
                </div>
              </td>
            </tr>
          </xsl:for-each>
        </table>
      </div>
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
		<xsl:value-of select="$andmed/urn:numerator/@value" />
          <xsl:text>:</xsl:text>
		<xsl:value-of select="$andmed/urn:denominator/@value" />
	  </xsl:when>
	  <xsl:when test="$andmed/urn:numerator/urn:high/@value and $andmed/urn:denominator/urn:high/@value">
		<xsl:text>&lt;</xsl:text>
		<xsl:if test="$andmed/urn:numerator/urn:high/@inclusive='true'">
			<xsl:text>=</xsl:text>
		</xsl:if>
		<xsl:value-of select="$andmed/urn:numerator/urn:high/@value" />
		<xsl:text>:</xsl:text>
		<xsl:value-of select="$andmed/urn:denominator/urn:high/@value" />
	  </xsl:when>
	  <xsl:when test="$andmed/urn:numerator/urn:low/@value and $andmed/urn:denominator/urn:low/@value">
		<xsl:text>&gt;</xsl:text>
		<xsl:if test="$andmed/urn:numerator/urn:low/@inclusive='true'">
			<xsl:text>=</xsl:text>
		</xsl:if>
		<xsl:value-of select="$andmed/urn:numerator/urn:low/@value" />
		<xsl:text>:</xsl:text>
		<xsl:value-of select="$andmed/urn:denominator/urn:low/@value" />
	  </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$andmed"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="LaboriVäärtusNormistVäljas">
    <xsl:param name="andmed"/>
    <xsl:variable name="väärtus">
      <xsl:call-template name="LaboriVäärtus">
        <xsl:with-param name="andmed" select="$andmed"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="referents" select="$andmed/../../../urn:referenceRange/urn:observationRange/urn:value"/>
    <xsl:choose>
      <xsl:when test="$referents/urn:low/@value and $referents/urn:high/@value">
        <xsl:choose>
          <xsl:when test="$referents/urn:low/@inclusive='true' and $referents/urn:high/@inclusive='true'">
            <xsl:if test="number($referents/urn:low/@value) > number($väärtus) or number($väärtus) > number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
          <xsl:when test="not($referents/urn:low/@inclusive='true') and $referents/urn:high/@inclusive='true'">
            <xsl:if test="number($referents/urn:low/@value) >= number($väärtus) or number($väärtus) > number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
          <xsl:when test="$referents/urn:low/@inclusive='true' and not($referents/urn:high/@inclusive='true')">
            <xsl:if test="number($referents/urn:low/@value) > number($väärtus) or number($väärtus) >= number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="$referents/urn:low/@value and not($referents/urn:high/@value)">
		<xsl:variable name="tulemusVäärtusHigh" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:high/@value"/>
		<xsl:variable name="tulemusVäärtusLow" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:low/@value"/>
        <xsl:choose>
		  <xsl:when test="$tulemusVäärtusLow and $referents/urn:low/@inclusice='true'">
			<xsl:if test="number($referents/urn:low/@value) > number($tulemusVäärtusLow)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		  <xsl:when test="$tulemusVäärtusLow and not($referents/urn:low/@inclusice='true')">
			<xsl:if test="number($referents/urn:low/@value) >= number($tulemusVäärtusLow)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		  <xsl:when test="$tulemusVäärtusHigh and $referents/urn:low/@inclusice='true'">
			<xsl:if test="number($referents/urn:low/@value) > number($tulemusVäärtusHigh)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		  <xsl:when test="$tulemusVäärtusHigh and not($referents/urn:low/@inclusice='true')">
			<xsl:if test="number($referents/urn:low/@value) >= number($tulemusVäärtusHigh)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
          <xsl:when test="$referents/urn:low/@inclusive='true'">
            <xsl:if test="number($referents/urn:low/@value) > number($väärtus)">abnormal_analysis_value</xsl:if>
          </xsl:when>
          <xsl:when test="not($referents/urn:low/@inclusive='true')">
            <xsl:if test="number($referents/urn:low/@value) >= number($väärtus)">abnormal_analysis_value</xsl:if>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="not($referents/urn:low/@value) and $referents/urn:high/@value">
		<xsl:variable name="tulemusVäärtusHigh" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:high/@value"/>
		<xsl:variable name="tulemusVäärtusLow" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:low/@value"/>
        <xsl:choose>
		  <xsl:when test="$tulemusVäärtusLow and $referents/urn:high/@inclusive='true'">
			<xsl:if test="number($tulemusVäärtusLow) > number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		  <xsl:when test="$tulemusVäärtusLow and not($referents/urn:high/@inclusive='true')">
			<xsl:if test="number($tulemusVäärtusLow) >= number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		  <xsl:when test="$tulemusVäärtusHigh">
			<xsl:if test="number($tulemusVäärtusHigh) > number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		  <xsl:when test="$tulemusVäärtusHigh and not($referents/urn:high/@inclusive='true')">
			<xsl:if test="number($tulemusVäärtusHigh) >= number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
          <xsl:when test="$referents/urn:high/@inclusive='true'">
            <xsl:if test="number($väärtus) > number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
          <xsl:when test="not($referents/urn:high/@inclusive='true')">
            <xsl:if test="number($väärtus) >= number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
	  <xsl:when test="$referents/urn:numerator/urn:high/@value and $referents/urn:denominator/urn:high/@value">
		<xsl:variable name="referentsVäärtus" select="$referents/urn:denominator/urn:high/@value"/>
		<xsl:variable name="tulemusVäärtus" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/@value"/>
	<xsl:variable name="tulemusVäärtusHigh" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/urn:high/@value"/>
	<xsl:variable name="tulemusVäärtusLow" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/urn:low/@value"/>
		<xsl:choose>
		  <xsl:when test="$tulemusVäärtusHigh or $tulemusVäärtusLow">
			<xsl:if test="number($tulemusVäärtusHigh) > number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
			<xsl:if test="number($tulemusVäärtusLow) > number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
          <xsl:when test="$referents/urn:numerator/urn:high/@inclusive='true'">
			<xsl:if test="number($tulemusVäärtus) > number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
          <xsl:when test="not($referents/urn:numerator/urn:high/@inclusive='true')">
			<xsl:if test="number($tulemusVäärtus) >= number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		</xsl:choose>
	  </xsl:when>
	  <xsl:when test="$referents/urn:numerator/urn:low/@value and $referents/urn:denominator/urn:low/@value">
		<xsl:variable name="referentsVäärtus" select="$referents/urn:denominator/urn:low/@value"/>
		<xsl:variable name="tulemusVäärtus" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/@value"/>
	<xsl:variable name="tulemusVäärtusHigh" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/urn:high/@value"/>
	<xsl:variable name="tulemusVäärtusLow" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/urn:low/@value"/>
		<xsl:choose>
		  <xsl:when test="$tulemusVäärtusHigh or $tulemusVäärtusLow">
			<xsl:if test="number($referentsVäärtus) > number($tulemusVäärtusHigh)">abnormal_analysis_value</xsl:if>
			<xsl:if test="number($referentsVäärtus) > number($tulemusVäärtusLow)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
          <xsl:when test="$referents/urn:numerator/urn:low/@inclusive='true'">
			<xsl:if test="number($referentsVäärtus) > number($tulemusVäärtus)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
          <xsl:when test="not($referents/urn:numerator/urn:low/@inclusive='true')">
			<xsl:if test="number($referentsVäärtus) >= number($tulemusVäärtus)">abnormal_analysis_value</xsl:if>
		  </xsl:when>
		</xsl:choose>
	  </xsl:when>
	  <xsl:when test="$referents/urn:numerator/@value and $referents/urn:denominator/@value">
		<xsl:variable name="referentsVäärtus" select="$referents/urn:denominator/@value"/>
		<xsl:variable name="tulemusVäärtus" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/@value"/>
		<xsl:variable name="tulemusVäärtusHigh" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/urn:high/@value"/>
		<xsl:variable name="tulemusVäärtusLow" select="$referents/../../../urn:entryRelationship/urn:observation/urn:value/urn:denominator/urn:low/@value"/>
		<xsl:choose>
			<xsl:when test="$tulemusVäärtusHigh or $tulemusVäärtusLow">
				<xsl:if test="number($tulemusVäärtusLow) > number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
				<xsl:if test="number($tulemusVäärtusHigh) > number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
			</xsl:when>
		    <xsl:when test="$referents/urn:numerator/@value">
			  <xsl:if test="number($tulemusVäärtus) > number($referentsVäärtus)">abnormal_analysis_value</xsl:if>
		    </xsl:when>
		</xsl:choose>
	  </xsl:when>
      <xsl:when test="$referents/@code">
        <xsl:if test="not($väärtus = $referents/@code)">abnormal_analysis_value</xsl:if>
      </xsl:when>
      <xsl:when test="not($referents/urn:low/@value) and not($referents/urn:high/@value) and $referents/text()">
        <xsl:if test="not($referents = $väärtus)">abnormal_analysis_value</xsl:if>
      </xsl:when>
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
		<xsl:if test="$ref/urn:low/@value" >
			<xsl:value-of select="$ref/urn:low/@value" />
		</xsl:if>
		<xsl:if test="$ref/urn:numerator/urn:low/@value and $ref/urn:denominator/urn:low/@value">
			<xsl:value-of select="$ref/urn:numerator/urn:low/@value" />
			<xsl:text>:</xsl:text>
			<xsl:value-of select="$ref/urn:denominator/urn:low/@value" />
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
			<xsl:value-of select="$ref/urn:numerator/urn:high/@value" />
			<xsl:text>:</xsl:text>
			<xsl:value-of select="$ref/urn:denominator/urn:high/@value" />
		</xsl:if>
      </xsl:when>
	  <xsl:when test="$ref/urn:numerator/@value and $ref/urn:denominator/@value">
		<xsl:value-of select="$ref/urn:numerator/@value" />
		<xsl:text>:</xsl:text>
		<xsl:value-of select="$ref/urn:denominator/@value" />
	  </xsl:when>
      <xsl:when test="$ref/@displayName">
        <xsl:value-of select="$ref/@displayName"/>
      </xsl:when>
    </xsl:choose>
    <xsl:text> </xsl:text>
    <xsl:value-of select="$ref/@unit"/>
  </xsl:template>
	<xsl:template name="Märkused">
		<xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='INFO']/urn:text/urn:paragraph[@ID='INFO']/urn:content">
			<div id="div[11]" class="tdTableBlock">
				<hr/>
				<a id="part_markused" class="bookmarklink"/>
				<h2 class="mainheader">Märkused</h2>
				<p class="text_content">
					<xsl:value-of select="."/>
				</p>
			</div>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="Raviarst">
		<xsl:for-each select="urn:author">
			<div class="tdTableBlock">
				<hr/>
				<xsl:for-each select="urn:assignedAuthor/urn:assignedPerson/urn:name">
					<div class="divOnLeft">
						<h2 class="subHeader">Raviarst/koostaja</h2>
						<h2>
							<span class="blueColor">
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
				<table class="middleTable">
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'tel:')]">
						<tr class="biggerText">
							<td>
								<b>Telefon: </b>
								<span>
									<xsl:value-of select="substring-after(@value, 'tel:')"/>
								</span>
							</td>
						</tr>
					</xsl:for-each>
					<xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'mailto:')]">
						<tr class="biggerText">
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
							<tr class="show_table_row_in_print">
								<td>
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
							<tr class="show_table_row_in_print">
								<td>
									<b>Telefon: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'tel:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
							<tr class="show_table_row_in_print">
								<td>
									<b>Email: </b>
									<span>
										<xsl:value-of select="substring-after(@value, 'mailto:')"/>
									</span>
								</td>
							</tr>
						</xsl:for-each>
						<xsl:for-each select="urn:telecom[starts-with(@value, 'fax:')]">
							<tr class="show_table_row_in_print">
								<td>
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
	<xsl:template name="DokumendiAndmed">
		<div class="tdTableBlock shrinkedSize div_show_only_in_print">
			<hr/>
			<xsl:for-each select="urn:effectiveTime">
				<h2 class="textMediumSize">Dokument kinnitatud 
          <span class="lighter_text">
						<xsl:call-template name="Kuupäev">
							<xsl:with-param name="kuupäev" select="@value"/>
						</xsl:call-template>
					</span>
				</h2>
			</xsl:for-each>
			<xsl:for-each select="urn:languageCode">
				<h2 class="textMediumSize lighter_text">Dokumendi keel: <xsl:value-of select="@code"/>
				</h2>
			</xsl:for-each>
			<xsl:for-each select="urn:confidentialityCode">
				<h2 class="textMediumSize lighter_text">Konfidentsiaalsus:</h2>
				<h2>Patsiendile: <span class="lighter_text">
						<xsl:value-of select="@displayName"/>
					</span>
				</h2>
				<xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.37.')]">
					<h2>Eestkostjale/usaldusisikule: <span class="lighter_text">
							<xsl:value-of select="@displayName"/>
						</span>
					</h2>
				</xsl:for-each>
				<xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.39.')]">
					<h2>Tervishoiutöötajale: <span class="lighter_text">
							<xsl:value-of select="@displayName"/>
						</span>
					</h2>
				</xsl:for-each>
			</xsl:for-each>
			<hr/>
			<xsl:for-each select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name">
				<div id="vastutaja" class="">
					<h2 class="textMediumSize">Vastutaja</h2>
					<h2 class="textBiggerSize">
						<span class="blueColor">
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
	<xsl:template name="Aadress">
		<xsl:param name="addr"/>
		<!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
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
		</xsl:choose>
	</xsl:template>
	<xsl:template name="AadressExt">
		<xsl:param name="addr"/>
		<!-- Narva mnt 7, Tartu, Tartumaa, Eesti, 51009 -->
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
		</xsl:choose>
	</xsl:template>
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
</xsl:stylesheet>
