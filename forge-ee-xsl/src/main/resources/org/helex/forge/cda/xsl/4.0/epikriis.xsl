<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet
  version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:urn="urn:hl7-org:v3"
  xmlns:mif="urn:hl7-org:v3/mif"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xmlns:ext="urn:hl7-EE-DL-Ext:v1"
  xmlns:msxsl="urn:schemas-microsoft-com:xslt"
  xmlns:exsl="http://exslt.org/common"
  extension-element-prefixes="exsl">

  <xsl:output method="html" version="1.0" encoding="UTF-8" omit-xml-declaration="yes" indent="yes" media-type="text/html"/>

  <xsl:template name="root" match="/urn:ClinicalDocument">
    <xsl:call-template name="Epikriis"></xsl:call-template>
  </xsl:template>

  <xsl:template name="Epikriis">
    <xsl:if test="system-property('xsl:vendor') = 'Microsoft'">
      <xsl:text disable-output-escaping="yes">
        <![CDATA[
          <!DOCTYPE html>
        ]]>
      </xsl:text>
    </xsl:if>
    <html>
      <head>
        <title>Epikriis</title>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
        <script type="text/javascript">
          <xsl:text disable-output-escaping="yes">
            <![CDATA[
              /* jQuery JavaScript Library v1.5.2 */
              (function (a, b) { function ci(a) { return d.isWindow(a) ? a : a.nodeType === 9 ? a.defaultView || a.parentWindow : !1 } function cf(a) { if (!b_[a]) { var b = d("<" + a + ">").appendTo("body"), c = b.css("display"); b.remove(); if (c === "none" || c === "") c = "block"; b_[a] = c } return b_[a] } function ce(a, b) { var c = {}; d.each(cd.concat.apply([], cd.slice(0, b)), function () { c[this] = a }); return c } function b$() { try { return new a.ActiveXObject("Microsoft.XMLHTTP") } catch (b) { } } function bZ() { try { return new a.XMLHttpRequest } catch (b) { } } function bY() { d(a).unload(function () { for (var a in bW) bW[a](0, 1) }) } function bS(a, c) { a.dataFilter && (c = a.dataFilter(c, a.dataType)); var e = a.dataTypes, f = {}, g, h, i = e.length, j, k = e[0], l, m, n, o, p; for (g = 1; g < i; g++) { if (g === 1) for (h in a.converters) typeof h === "string" && (f[h.toLowerCase()] = a.converters[h]); l = k, k = e[g]; if (k === "*") k = l; else if (l !== "*" && l !== k) { m = l + " " + k, n = f[m] || f["* " + k]; if (!n) { p = b; for (o in f) { j = o.split(" "); if (j[0] === l || j[0] === "*") { p = f[j[1] + " " + k]; if (p) { o = f[o], o === !0 ? n = p : p === !0 && (n = o); break } } } } !n && !p && d.error("No conversion from " + m.replace(" ", " to ")), n !== !0 && (c = n ? n(c) : p(o(c))) } } return c } function bR(a, c, d) { var e = a.contents, f = a.dataTypes, g = a.responseFields, h, i, j, k; for (i in g) i in d && (c[g[i]] = d[i]); while (f[0] === "*") f.shift(), h === b && (h = a.mimeType || c.getResponseHeader("content-type")); if (h) for (i in e) if (e[i] && e[i].test(h)) { f.unshift(i); break } if (f[0] in d) j = f[0]; else { for (i in d) { if (!f[0] || a.converters[i + " " + f[0]]) { j = i; break } k || (k = i) } j = j || k } if (j) { j !== f[0] && f.unshift(j); return d[j] } } function bQ(a, b, c, e) { if (d.isArray(b) && b.length) d.each(b, function (b, f) { c || bs.test(a) ? e(a, f) : bQ(a + "[" + (typeof f === "object" || d.isArray(f) ? b : "") + "]", f, c, e) }); else if (c || b == null || typeof b !== "object") e(a, b); else if (d.isArray(b) || d.isEmptyObject(b)) e(a, ""); else for (var f in b) bQ(a + "[" + f + "]", b[f], c, e) } function bP(a, c, d, e, f, g) { f = f || c.dataTypes[0], g = g || {}, g[f] = !0; var h = a[f], i = 0, j = h ? h.length : 0, k = a === bJ, l; for (; i < j && (k || !l) ; i++) l = h[i](c, d, e), typeof l === "string" && (!k || g[l] ? l = b : (c.dataTypes.unshift(l), l = bP(a, c, d, e, l, g))); (k || !l) && !g["*"] && (l = bP(a, c, d, e, "*", g)); return l } function bO(a) { return function (b, c) { typeof b !== "string" && (c = b, b = "*"); if (d.isFunction(c)) { var e = b.toLowerCase().split(bD), f = 0, g = e.length, h, i, j; for (; f < g; f++) h = e[f], j = /^\+/.test(h), j && (h = h.substr(1) || "*"), i = a[h] = a[h] || [], i[j ? "unshift" : "push"](c) } } } function bq(a, b, c) { var e = b === "width" ? bk : bl, f = b === "width" ? a.offsetWidth : a.offsetHeight; if (c === "border") return f; d.each(e, function () { c || (f -= parseFloat(d.css(a, "padding" + this)) || 0), c === "margin" ? f += parseFloat(d.css(a, "margin" + this)) || 0 : f -= parseFloat(d.css(a, "border" + this + "Width")) || 0 }); return f } function bc(a, b) { b.src ? d.ajax({ url: b.src, async: !1, dataType: "script" }) : d.globalEval(b.text || b.textContent || b.innerHTML || ""), b.parentNode && b.parentNode.removeChild(b) } function bb(a) { return "getElementsByTagName" in a ? a.getElementsByTagName("*") : "querySelectorAll" in a ? a.querySelectorAll("*") : [] } function ba(a, b) { if (b.nodeType === 1) { var c = b.nodeName.toLowerCase(); b.clearAttributes(), b.mergeAttributes(a); if (c === "object") b.outerHTML = a.outerHTML; else if (c !== "input" || a.type !== "checkbox" && a.type !== "radio") { if (c === "option") b.selected = a.defaultSelected; else if (c === "input" || c === "textarea") b.defaultValue = a.defaultValue } else a.checked && (b.defaultChecked = b.checked = a.checked), b.value !== a.value && (b.value = a.value); b.removeAttribute(d.expando) } } function _(a, b) { if (b.nodeType === 1 && d.hasData(a)) { var c = d.expando, e = d.data(a), f = d.data(b, e); if (e = e[c]) { var g = e.events; f = f[c] = d.extend({}, e); if (g) { delete f.handle, f.events = {}; for (var h in g) for (var i = 0, j = g[h].length; i < j; i++) d.event.add(b, h + (g[h][i].namespace ? "." : "") + g[h][i].namespace, g[h][i], g[h][i].data) } } } } function $(a, b) { return d.nodeName(a, "table") ? a.getElementsByTagName("tbody")[0] || a.appendChild(a.ownerDocument.createElement("tbody")) : a } function Q(a, b, c) { if (d.isFunction(b)) return d.grep(a, function (a, d) { var e = !!b.call(a, d, a); return e === c }); if (b.nodeType) return d.grep(a, function (a, d) { return a === b === c }); if (typeof b === "string") { var e = d.grep(a, function (a) { return a.nodeType === 1 }); if (L.test(b)) return d.filter(b, e, !c); b = d.filter(b, e) } return d.grep(a, function (a, e) { return d.inArray(a, b) >= 0 === c }) } function P(a) { return !a || !a.parentNode || a.parentNode.nodeType === 11 } function H(a, b) { return (a && a !== "*" ? a + "." : "") + b.replace(t, "`").replace(u, "&") } function G(a) { var b, c, e, f, g, h, i, j, k, l, m, n, o, p = [], q = [], s = d._data(this, "events"); if (a.liveFired !== this && s && s.live && !a.target.disabled && (!a.button || a.type !== "click")) { a.namespace && (n = new RegExp("(^|\\.)" + a.namespace.split(".").join("\\.(?:.*\\.)?") + "(\\.|$)")), a.liveFired = this; var t = s.live.slice(0); for (i = 0; i < t.length; i++) g = t[i], g.origType.replace(r, "") === a.type ? q.push(g.selector) : t.splice(i--, 1); f = d(a.target).closest(q, a.currentTarget); for (j = 0, k = f.length; j < k; j++) { m = f[j]; for (i = 0; i < t.length; i++) { g = t[i]; if (m.selector === g.selector && (!n || n.test(g.namespace)) && !m.elem.disabled) { h = m.elem, e = null; if (g.preType === "mouseenter" || g.preType === "mouseleave") a.type = g.preType, e = d(a.relatedTarget).closest(g.selector)[0]; (!e || e !== h) && p.push({ elem: h, handleObj: g, level: m.level }) } } } for (j = 0, k = p.length; j < k; j++) { f = p[j]; if (c && f.level > c) break; a.currentTarget = f.elem, a.data = f.handleObj.data, a.handleObj = f.handleObj, o = f.handleObj.origHandler.apply(f.elem, arguments); if (o === !1 || a.isPropagationStopped()) { c = f.level, o === !1 && (b = !1); if (a.isImmediatePropagationStopped()) break } } return b } } function E(a, c, e) { var f = d.extend({}, e[0]); f.type = a, f.originalEvent = {}, f.liveFired = b, d.event.handle.call(c, f), f.isDefaultPrevented() && e[0].preventDefault() } function y() { return !0 } function x() { return !1 } function i(a) { for (var b in a) if (b !== "toJSON") return !1; return !0 } function h(a, c, e) { if (e === b && a.nodeType === 1) { e = a.getAttribute("data-" + c); if (typeof e === "string") { try { e = e === "true" ? !0 : e === "false" ? !1 : e === "null" ? null : d.isNaN(e) ? g.test(e) ? d.parseJSON(e) : e : parseFloat(e) } catch (f) { } d.data(a, c, e) } else e = b } return e } var c = a.document, d = function () { function G() { if (!d.isReady) { try { c.documentElement.doScroll("left") } catch (a) { setTimeout(G, 1); return } d.ready() } } var d = function (a, b) { return new d.fn.init(a, b, g) }, e = a.jQuery, f = a.$, g, h = /^(?:[^<]*(<[\w\W]+>)[^>]*$|#([\w\-]+)$)/, i = /\S/, j = /^\s+/, k = /\s+$/, l = /\d/, m = /^<(\w+)\s*\/?>(?:<\/\1>)?$/, n = /^[\],:{}\s]*$/, o = /\\(?:["\\\/bfnrt]|u[0-9a-fA-F]{4})/g, p = /"[^"\\\n\r]*"|true|false|null|-?\d+(?:\.\d*)?(?:[eE][+\-]?\d+)?/g, q = /(?:^|:|,)(?:\s*\[)+/g, r = /(webkit)[ \/]([\w.]+)/, s = /(opera)(?:.*version)?[ \/]([\w.]+)/, t = /(msie) ([\w.]+)/, u = /(mozilla)(?:.*? rv:([\w.]+))?/, v = navigator.userAgent, w, x, y, z = Object.prototype.toString, A = Object.prototype.hasOwnProperty, B = Array.prototype.push, C = Array.prototype.slice, D = String.prototype.trim, E = Array.prototype.indexOf, F = {}; d.fn = d.prototype = { constructor: d, init: function (a, e, f) { var g, i, j, k; if (!a) return this; if (a.nodeType) { this.context = this[0] = a, this.length = 1; return this } if (a === "body" && !e && c.body) { this.context = c, this[0] = c.body, this.selector = "body", this.length = 1; return this } if (typeof a === "string") { g = h.exec(a); if (!g || !g[1] && e) return !e || e.jquery ? (e || f).find(a) : this.constructor(e).find(a); if (g[1]) { e = e instanceof d ? e[0] : e, k = e ? e.ownerDocument || e : c, j = m.exec(a), j ? d.isPlainObject(e) ? (a = [c.createElement(j[1])], d.fn.attr.call(a, e, !0)) : a = [k.createElement(j[1])] : (j = d.buildFragment([g[1]], [k]), a = (j.cacheable ? d.clone(j.fragment) : j.fragment).childNodes); return d.merge(this, a) } i = c.getElementById(g[2]); if (i && i.parentNode) { if (i.id !== g[2]) return f.find(a); this.length = 1, this[0] = i } this.context = c, this.selector = a; return this } if (d.isFunction(a)) return f.ready(a); a.selector !== b && (this.selector = a.selector, this.context = a.context); return d.makeArray(a, this) }, selector: "", jquery: "1.5.2", length: 0, size: function () { return this.length }, toArray: function () { return C.call(this, 0) }, get: function (a) { return a == null ? this.toArray() : a < 0 ? this[this.length + a] : this[a] }, pushStack: function (a, b, c) { var e = this.constructor(); d.isArray(a) ? B.apply(e, a) : d.merge(e, a), e.prevObject = this, e.context = this.context, b === "find" ? e.selector = this.selector + (this.selector ? " " : "") + c : b && (e.selector = this.selector + "." + b + "(" + c + ")"); return e }, each: function (a, b) { return d.each(this, a, b) }, ready: function (a) { d.bindReady(), x.done(a); return this }, eq: function (a) { return a === -1 ? this.slice(a) : this.slice(a, +a + 1) }, first: function () { return this.eq(0) }, last: function () { return this.eq(-1) }, slice: function () { return this.pushStack(C.apply(this, arguments), "slice", C.call(arguments).join(",")) }, map: function (a) { return this.pushStack(d.map(this, function (b, c) { return a.call(b, c, b) })) }, end: function () { return this.prevObject || this.constructor(null) }, push: B, sort: [].sort, splice: [].splice }, d.fn.init.prototype = d.fn, d.extend = d.fn.extend = function () { var a, c, e, f, g, h, i = arguments[0] || {}, j = 1, k = arguments.length, l = !1; typeof i === "boolean" && (l = i, i = arguments[1] || {}, j = 2), typeof i !== "object" && !d.isFunction(i) && (i = {}), k === j && (i = this, --j); for (; j < k; j++) if ((a = arguments[j]) != null) for (c in a) { e = i[c], f = a[c]; if (i === f) continue; l && f && (d.isPlainObject(f) || (g = d.isArray(f))) ? (g ? (g = !1, h = e && d.isArray(e) ? e : []) : h = e && d.isPlainObject(e) ? e : {}, i[c] = d.extend(l, h, f)) : f !== b && (i[c] = f) } return i }, d.extend({ noConflict: function (b) { a.$ = f, b && (a.jQuery = e); return d }, isReady: !1, readyWait: 1, ready: function (a) { a === !0 && d.readyWait--; if (!d.readyWait || a !== !0 && !d.isReady) { if (!c.body) return setTimeout(d.ready, 1); d.isReady = !0; if (a !== !0 && --d.readyWait > 0) return; x.resolveWith(c, [d]), d.fn.trigger && d(c).trigger("ready").unbind("ready") } }, bindReady: function () { if (!x) { x = d._Deferred(); if (c.readyState === "complete") return setTimeout(d.ready, 1); if (c.addEventListener) c.addEventListener("DOMContentLoaded", y, !1), a.addEventListener("load", d.ready, !1); else if (c.attachEvent) { c.attachEvent("onreadystatechange", y), a.attachEvent("onload", d.ready); var b = !1; try { b = a.frameElement == null } catch (e) { } c.documentElement.doScroll && b && G() } } }, isFunction: function (a) { return d.type(a) === "function" }, isArray: Array.isArray || function (a) { return d.type(a) === "array" }, isWindow: function (a) { return a && typeof a === "object" && "setInterval" in a }, isNaN: function (a) { return a == null || !l.test(a) || isNaN(a) }, type: function (a) { return a == null ? String(a) : F[z.call(a)] || "object" }, isPlainObject: function (a) { if (!a || d.type(a) !== "object" || a.nodeType || d.isWindow(a)) return !1; if (a.constructor && !A.call(a, "constructor") && !A.call(a.constructor.prototype, "isPrototypeOf")) return !1; var c; for (c in a) { } return c === b || A.call(a, c) }, isEmptyObject: function (a) { for (var b in a) return !1; return !0 }, error: function (a) { throw a }, parseJSON: function (b) { if (typeof b !== "string" || !b) return null; b = d.trim(b); if (n.test(b.replace(o, "@").replace(p, "]").replace(q, ""))) return a.JSON && a.JSON.parse ? a.JSON.parse(b) : (new Function("return " + b))(); d.error("Invalid JSON: " + b) }, parseXML: function (b, c, e) { a.DOMParser ? (e = new DOMParser, c = e.parseFromString(b, "text/xml")) : (c = new ActiveXObject("Microsoft.XMLDOM"), c.async = "false", c.loadXML(b)), e = c.documentElement, (!e || !e.nodeName || e.nodeName === "parsererror") && d.error("Invalid XML: " + b); return c }, noop: function () { }, globalEval: function (a) { if (a && i.test(a)) { var b = c.head || c.getElementsByTagName("head")[0] || c.documentElement, e = c.createElement("script"); d.support.scriptEval() ? e.appendChild(c.createTextNode(a)) : e.text = a, b.insertBefore(e, b.firstChild), b.removeChild(e) } }, nodeName: function (a, b) { return a.nodeName && a.nodeName.toUpperCase() === b.toUpperCase() }, each: function (a, c, e) { var f, g = 0, h = a.length, i = h === b || d.isFunction(a); if (e) { if (i) { for (f in a) if (c.apply(a[f], e) === !1) break } else for (; g < h;) if (c.apply(a[g++], e) === !1) break } else if (i) { for (f in a) if (c.call(a[f], f, a[f]) === !1) break } else for (var j = a[0]; g < h && c.call(j, g, j) !== !1; j = a[++g]) { } return a }, trim: D ? function (a) { return a == null ? "" : D.call(a) } : function (a) { return a == null ? "" : (a + "").replace(j, "").replace(k, "") }, makeArray: function (a, b) { var c = b || []; if (a != null) { var e = d.type(a); a.length == null || e === "string" || e === "function" || e === "regexp" || d.isWindow(a) ? B.call(c, a) : d.merge(c, a) } return c }, inArray: function (a, b) { if (b.indexOf) return b.indexOf(a); for (var c = 0, d = b.length; c < d; c++) if (b[c] === a) return c; return -1 }, merge: function (a, c) { var d = a.length, e = 0; if (typeof c.length === "number") for (var f = c.length; e < f; e++) a[d++] = c[e]; else while (c[e] !== b) a[d++] = c[e++]; a.length = d; return a }, grep: function (a, b, c) { var d = [], e; c = !!c; for (var f = 0, g = a.length; f < g; f++) e = !!b(a[f], f), c !== e && d.push(a[f]); return d }, map: function (a, b, c) { var d = [], e; for (var f = 0, g = a.length; f < g; f++) e = b(a[f], f, c), e != null && (d[d.length] = e); return d.concat.apply([], d) }, guid: 1, proxy: function (a, c, e) { arguments.length === 2 && (typeof c === "string" ? (e = a, a = e[c], c = b) : c && !d.isFunction(c) && (e = c, c = b)), !c && a && (c = function () { return a.apply(e || this, arguments) }), a && (c.guid = a.guid = a.guid || c.guid || d.guid++); return c }, access: function (a, c, e, f, g, h) { var i = a.length; if (typeof c === "object") { for (var j in c) d.access(a, j, c[j], f, g, e); return a } if (e !== b) { f = !h && f && d.isFunction(e); for (var k = 0; k < i; k++) g(a[k], c, f ? e.call(a[k], k, g(a[k], c)) : e, h); return a } return i ? g(a[0], c) : b }, now: function () { return (new Date).getTime() }, uaMatch: function (a) { a = a.toLowerCase(); var b = r.exec(a) || s.exec(a) || t.exec(a) || a.indexOf("compatible") < 0 && u.exec(a) || []; return { browser: b[1] || "", version: b[2] || "0" } }, sub: function () { function a(b, c) { return new a.fn.init(b, c) } d.extend(!0, a, this), a.superclass = this, a.fn = a.prototype = this(), a.fn.constructor = a, a.subclass = this.subclass, a.fn.init = function b(b, c) { c && c instanceof d && !(c instanceof a) && (c = a(c)); return d.fn.init.call(this, b, c, e) }, a.fn.init.prototype = a.fn; var e = a(c); return a }, browser: {} }), d.each("Boolean Number String Function Array Date RegExp Object".split(" "), function (a, b) { F["[object " + b + "]"] = b.toLowerCase() }), w = d.uaMatch(v), w.browser && (d.browser[w.browser] = !0, d.browser.version = w.version), d.browser.webkit && (d.browser.safari = !0), E && (d.inArray = function (a, b) { return E.call(b, a) }), i.test(" ") && (j = /^[\s\xA0]+/, k = /[\s\xA0]+$/), g = d(c), c.addEventListener ? y = function () { c.removeEventListener("DOMContentLoaded", y, !1), d.ready() } : c.attachEvent && (y = function () { c.readyState === "complete" && (c.detachEvent("onreadystatechange", y), d.ready()) }); return d }(), e = "then done fail isResolved isRejected promise".split(" "), f = [].slice; d.extend({ _Deferred: function () { var a = [], b, c, e, f = { done: function () { if (!e) { var c = arguments, g, h, i, j, k; b && (k = b, b = 0); for (g = 0, h = c.length; g < h; g++) i = c[g], j = d.type(i), j === "array" ? f.done.apply(f, i) : j === "function" && a.push(i); k && f.resolveWith(k[0], k[1]) } return this }, resolveWith: function (d, f) { if (!e && !b && !c) { f = f || [], c = 1; try { while (a[0]) a.shift().apply(d, f) } finally { b = [d, f], c = 0 } } return this }, resolve: function () { f.resolveWith(this, arguments); return this }, isResolved: function () { return c || b }, cancel: function () { e = 1, a = []; return this } }; return f }, Deferred: function (a) { var b = d._Deferred(), c = d._Deferred(), f; d.extend(b, { then: function (a, c) { b.done(a).fail(c); return this }, fail: c.done, rejectWith: c.resolveWith, reject: c.resolve, isRejected: c.isResolved, promise: function (a) { if (a == null) { if (f) return f; f = a = {} } var c = e.length; while (c--) a[e[c]] = b[e[c]]; return a } }), b.done(c.cancel).fail(b.cancel), delete b.cancel, a && a.call(b, b); return b }, when: function (a) { function i(a) { return function (c) { b[a] = arguments.length > 1 ? f.call(arguments, 0) : c, --g || h.resolveWith(h, f.call(b, 0)) } } var b = arguments, c = 0, e = b.length, g = e, h = e <= 1 && a && d.isFunction(a.promise) ? a : d.Deferred(); if (e > 1) { for (; c < e; c++) b[c] && d.isFunction(b[c].promise) ? b[c].promise().then(i(c), h.reject) : --g; g || h.resolveWith(h, b) } else h !== a && h.resolveWith(h, e ? [a] : []); return h.promise() } }), function () { d.support = {}; var b = c.createElement("div"); b.style.display = "none", b.innerHTML = "   <link/><table></table><a href='/a' style='color:red;float:left;opacity:.55;'>a</a><input type='checkbox'/>"; var e = b.getElementsByTagName("*"), f = b.getElementsByTagName("a")[0], g = c.createElement("select"), h = g.appendChild(c.createElement("option")), i = b.getElementsByTagName("input")[0]; if (e && e.length && f) { d.support = { leadingWhitespace: b.firstChild.nodeType === 3, tbody: !b.getElementsByTagName("tbody").length, htmlSerialize: !!b.getElementsByTagName("link").length, style: /red/.test(f.getAttribute("style")), hrefNormalized: f.getAttribute("href") === "/a", opacity: /^0.55$/.test(f.style.opacity), cssFloat: !!f.style.cssFloat, checkOn: i.value === "on", optSelected: h.selected, deleteExpando: !0, optDisabled: !1, checkClone: !1, noCloneEvent: !0, noCloneChecked: !0, boxModel: null, inlineBlockNeedsLayout: !1, shrinkWrapBlocks: !1, reliableHiddenOffsets: !0, reliableMarginRight: !0 }, i.checked = !0, d.support.noCloneChecked = i.cloneNode(!0).checked, g.disabled = !0, d.support.optDisabled = !h.disabled; var j = null; d.support.scriptEval = function () { if (j === null) { var b = c.documentElement, e = c.createElement("script"), f = "script" + d.now(); try { e.appendChild(c.createTextNode("window." + f + "=1;")) } catch (g) { } b.insertBefore(e, b.firstChild), a[f] ? (j = !0, delete a[f]) : j = !1, b.removeChild(e) } return j }; try { delete b.test } catch (k) { d.support.deleteExpando = !1 } !b.addEventListener && b.attachEvent && b.fireEvent && (b.attachEvent("onclick", function l() { d.support.noCloneEvent = !1, b.detachEvent("onclick", l) }), b.cloneNode(!0).fireEvent("onclick")), b = c.createElement("div"), b.innerHTML = "<input type='radio' name='radiotest' checked='checked'/>"; var m = c.createDocumentFragment(); m.appendChild(b.firstChild), d.support.checkClone = m.cloneNode(!0).cloneNode(!0).lastChild.checked, d(function () { var a = c.createElement("div"), b = c.getElementsByTagName("body")[0]; if (b) { a.style.width = a.style.paddingLeft = "1px", b.appendChild(a), d.boxModel = d.support.boxModel = a.offsetWidth === 2, "zoom" in a.style && (a.style.display = "inline", a.style.zoom = 1, d.support.inlineBlockNeedsLayout = a.offsetWidth === 2, a.style.display = "", a.innerHTML = "<div style='width:4px;'></div>", d.support.shrinkWrapBlocks = a.offsetWidth !== 2), a.innerHTML = "<table><tr><td style='padding:0;border:0;display:none'></td><td>t</td></tr></table>"; var e = a.getElementsByTagName("td"); d.support.reliableHiddenOffsets = e[0].offsetHeight === 0, e[0].style.display = "", e[1].style.display = "none", d.support.reliableHiddenOffsets = d.support.reliableHiddenOffsets && e[0].offsetHeight === 0, a.innerHTML = "", c.defaultView && c.defaultView.getComputedStyle && (a.style.width = "1px", a.style.marginRight = "0", d.support.reliableMarginRight = (parseInt(c.defaultView.getComputedStyle(a, null).marginRight, 10) || 0) === 0), b.removeChild(a).style.display = "none", a = e = null } }); var n = function (a) { var b = c.createElement("div"); a = "on" + a; if (!b.attachEvent) return !0; var d = a in b; d || (b.setAttribute(a, "return;"), d = typeof b[a] === "function"); return d }; d.support.submitBubbles = n("submit"), d.support.changeBubbles = n("change"), b = e = f = null } }(); var g = /^(?:\{.*\}|\[.*\])$/; d.extend({ cache: {}, uuid: 0, expando: "jQuery" + (d.fn.jquery + Math.random()).replace(/\D/g, ""), noData: { embed: !0, object: "clsid:D27CDB6E-AE6D-11cf-96B8-444553540000", applet: !0 }, hasData: function (a) { a = a.nodeType ? d.cache[a[d.expando]] : a[d.expando]; return !!a && !i(a) }, data: function (a, c, e, f) { if (d.acceptData(a)) { var g = d.expando, h = typeof c === "string", i, j = a.nodeType, k = j ? d.cache : a, l = j ? a[d.expando] : a[d.expando] && d.expando; if ((!l || f && l && !k[l][g]) && h && e === b) return; l || (j ? a[d.expando] = l = ++d.uuid : l = d.expando), k[l] || (k[l] = {}, j || (k[l].toJSON = d.noop)); if (typeof c === "object" || typeof c === "function") f ? k[l][g] = d.extend(k[l][g], c) : k[l] = d.extend(k[l], c); i = k[l], f && (i[g] || (i[g] = {}), i = i[g]), e !== b && (i[c] = e); if (c === "events" && !i[c]) return i[g] && i[g].events; return h ? i[c] : i } }, removeData: function (b, c, e) { if (d.acceptData(b)) { var f = d.expando, g = b.nodeType, h = g ? d.cache : b, j = g ? b[d.expando] : d.expando; if (!h[j]) return; if (c) { var k = e ? h[j][f] : h[j]; if (k) { delete k[c]; if (!i(k)) return } } if (e) { delete h[j][f]; if (!i(h[j])) return } var l = h[j][f]; d.support.deleteExpando || h != a ? delete h[j] : h[j] = null, l ? (h[j] = {}, g || (h[j].toJSON = d.noop), h[j][f] = l) : g && (d.support.deleteExpando ? delete b[d.expando] : b.removeAttribute ? b.removeAttribute(d.expando) : b[d.expando] = null) } }, _data: function (a, b, c) { return d.data(a, b, c, !0) }, acceptData: function (a) { if (a.nodeName) { var b = d.noData[a.nodeName.toLowerCase()]; if (b) return b !== !0 && a.getAttribute("classid") === b } return !0 } }), d.fn.extend({ data: function (a, c) { var e = null; if (typeof a === "undefined") { if (this.length) { e = d.data(this[0]); if (this[0].nodeType === 1) { var f = this[0].attributes, g; for (var i = 0, j = f.length; i < j; i++) g = f[i].name, g.indexOf("data-") === 0 && (g = g.substr(5), h(this[0], g, e[g])) } } return e } if (typeof a === "object") return this.each(function () { d.data(this, a) }); var k = a.split("."); k[1] = k[1] ? "." + k[1] : ""; if (c === b) { e = this.triggerHandler("getData" + k[1] + "!", [k[0]]), e === b && this.length && (e = d.data(this[0], a), e = h(this[0], a, e)); return e === b && k[1] ? this.data(k[0]) : e } return this.each(function () { var b = d(this), e = [k[0], c]; b.triggerHandler("setData" + k[1] + "!", e), d.data(this, a, c), b.triggerHandler("changeData" + k[1] + "!", e) }) }, removeData: function (a) { return this.each(function () { d.removeData(this, a) }) } }), d.extend({ queue: function (a, b, c) { if (a) { b = (b || "fx") + "queue"; var e = d._data(a, b); if (!c) return e || []; !e || d.isArray(c) ? e = d._data(a, b, d.makeArray(c)) : e.push(c); return e } }, dequeue: function (a, b) { b = b || "fx"; var c = d.queue(a, b), e = c.shift(); e === "inprogress" && (e = c.shift()), e && (b === "fx" && c.unshift("inprogress"), e.call(a, function () { d.dequeue(a, b) })), c.length || d.removeData(a, b + "queue", !0) } }), d.fn.extend({ queue: function (a, c) { typeof a !== "string" && (c = a, a = "fx"); if (c === b) return d.queue(this[0], a); return this.each(function (b) { var e = d.queue(this, a, c); a === "fx" && e[0] !== "inprogress" && d.dequeue(this, a) }) }, dequeue: function (a) { return this.each(function () { d.dequeue(this, a) }) }, delay: function (a, b) { a = d.fx ? d.fx.speeds[a] || a : a, b = b || "fx"; return this.queue(b, function () { var c = this; setTimeout(function () { d.dequeue(c, b) }, a) }) }, clearQueue: function (a) { return this.queue(a || "fx", []) } }); var j = /[\n\t\r]/g, k = /\s+/, l = /\r/g, m = /^(?:href|src|style)$/, n = /^(?:button|input)$/i, o = /^(?:button|input|object|select|textarea)$/i, p = /^a(?:rea)?$/i, q = /^(?:radio|checkbox)$/i; d.props = { "for": "htmlFor", "class": "className", readonly: "readOnly", maxlength: "maxLength", cellspacing: "cellSpacing", rowspan: "rowSpan", colspan: "colSpan", tabindex: "tabIndex", usemap: "useMap", frameborder: "frameBorder" }, d.fn.extend({ attr: function (a, b) { return d.access(this, a, b, !0, d.attr) }, removeAttr: function (a, b) { return this.each(function () { d.attr(this, a, ""), this.nodeType === 1 && this.removeAttribute(a) }) }, addClass: function (a) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c.addClass(a.call(this, b, c.attr("class"))) }); if (a && typeof a === "string") { var b = (a || "").split(k); for (var c = 0, e = this.length; c < e; c++) { var f = this[c]; if (f.nodeType === 1) if (f.className) { var g = " " + f.className + " ", h = f.className; for (var i = 0, j = b.length; i < j; i++) g.indexOf(" " + b[i] + " ") < 0 && (h += " " + b[i]); f.className = d.trim(h) } else f.className = a } } return this }, removeClass: function (a) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c.removeClass(a.call(this, b, c.attr("class"))) }); if (a && typeof a === "string" || a === b) { var c = (a || "").split(k); for (var e = 0, f = this.length; e < f; e++) { var g = this[e]; if (g.nodeType === 1 && g.className) if (a) { var h = (" " + g.className + " ").replace(j, " "); for (var i = 0, l = c.length; i < l; i++) h = h.replace(" " + c[i] + " ", " "); g.className = d.trim(h) } else g.className = "" } } return this }, toggleClass: function (a, b) { var c = typeof a, e = typeof b === "boolean"; if (d.isFunction(a)) return this.each(function (c) { var e = d(this); e.toggleClass(a.call(this, c, e.attr("class"), b), b) }); return this.each(function () { if (c === "string") { var f, g = 0, h = d(this), i = b, j = a.split(k); while (f = j[g++]) i = e ? i : !h.hasClass(f), h[i ? "addClass" : "removeClass"](f) } else if (c === "undefined" || c === "boolean") this.className && d._data(this, "__className__", this.className), this.className = this.className || a === !1 ? "" : d._data(this, "__className__") || "" }) }, hasClass: function (a) { var b = " " + a + " "; for (var c = 0, d = this.length; c < d; c++) if ((" " + this[c].className + " ").replace(j, " ").indexOf(b) > -1) return !0; return !1 }, val: function (a) { if (!arguments.length) { var c = this[0]; if (c) { if (d.nodeName(c, "option")) { var e = c.attributes.value; return !e || e.specified ? c.value : c.text } if (d.nodeName(c, "select")) { var f = c.selectedIndex, g = [], h = c.options, i = c.type === "select-one"; if (f < 0) return null; for (var j = i ? f : 0, k = i ? f + 1 : h.length; j < k; j++) { var m = h[j]; if (m.selected && (d.support.optDisabled ? !m.disabled : m.getAttribute("disabled") === null) && (!m.parentNode.disabled || !d.nodeName(m.parentNode, "optgroup"))) { a = d(m).val(); if (i) return a; g.push(a) } } if (i && !g.length && h.length) return d(h[f]).val(); return g } if (q.test(c.type) && !d.support.checkOn) return c.getAttribute("value") === null ? "on" : c.value; return (c.value || "").replace(l, "") } return b } var n = d.isFunction(a); return this.each(function (b) { var c = d(this), e = a; if (this.nodeType === 1) { n && (e = a.call(this, b, c.val())), e == null ? e = "" : typeof e === "number" ? e += "" : d.isArray(e) && (e = d.map(e, function (a) { return a == null ? "" : a + "" })); if (d.isArray(e) && q.test(this.type)) this.checked = d.inArray(c.val(), e) >= 0; else if (d.nodeName(this, "select")) { var f = d.makeArray(e); d("option", this).each(function () { this.selected = d.inArray(d(this).val(), f) >= 0 }), f.length || (this.selectedIndex = -1) } else this.value = e } }) } }), d.extend({ attrFn: { val: !0, css: !0, html: !0, text: !0, data: !0, width: !0, height: !0, offset: !0 }, attr: function (a, c, e, f) { if (!a || a.nodeType === 3 || a.nodeType === 8 || a.nodeType === 2) return b; if (f && c in d.attrFn) return d(a)[c](e); var g = a.nodeType !== 1 || !d.isXMLDoc(a), h = e !== b; c = g && d.props[c] || c; if (a.nodeType === 1) { var i = m.test(c); if (c === "selected" && !d.support.optSelected) { var j = a.parentNode; j && (j.selectedIndex, j.parentNode && j.parentNode.selectedIndex) } if ((c in a || a[c] !== b) && g && !i) { h && (c === "type" && n.test(a.nodeName) && a.parentNode && d.error("type property can't be changed"), e === null ? a.nodeType === 1 && a.removeAttribute(c) : a[c] = e); if (d.nodeName(a, "form") && a.getAttributeNode(c)) return a.getAttributeNode(c).nodeValue; if (c === "tabIndex") { var k = a.getAttributeNode("tabIndex"); return k && k.specified ? k.value : o.test(a.nodeName) || p.test(a.nodeName) && a.href ? 0 : b } return a[c] } if (!d.support.style && g && c === "style") { h && (a.style.cssText = "" + e); return a.style.cssText } h && a.setAttribute(c, "" + e); if (!a.attributes[c] && (a.hasAttribute && !a.hasAttribute(c))) return b; var l = !d.support.hrefNormalized && g && i ? a.getAttribute(c, 2) : a.getAttribute(c); return l === null ? b : l } h && (a[c] = e); return a[c] } }); var r = /\.(.*)$/, s = /^(?:textarea|input|select)$/i, t = /\./g, u = / /g, v = /[^\w\s.|`]/g, w = function (a) { return a.replace(v, "\\$&") }; d.event = { add: function (c, e, f, g) { if (c.nodeType !== 3 && c.nodeType !== 8) { try { d.isWindow(c) && (c !== a && !c.frameElement) && (c = a) } catch (h) { } if (f === !1) f = x; else if (!f) return; var i, j; f.handler && (i = f, f = i.handler), f.guid || (f.guid = d.guid++); var k = d._data(c); if (!k) return; var l = k.events, m = k.handle; l || (k.events = l = {}), m || (k.handle = m = function (a) { return typeof d !== "undefined" && d.event.triggered !== a.type ? d.event.handle.apply(m.elem, arguments) : b }), m.elem = c, e = e.split(" "); var n, o = 0, p; while (n = e[o++]) { j = i ? d.extend({}, i) : { handler: f, data: g }, n.indexOf(".") > -1 ? (p = n.split("."), n = p.shift(), j.namespace = p.slice(0).sort().join(".")) : (p = [], j.namespace = ""), j.type = n, j.guid || (j.guid = f.guid); var q = l[n], r = d.event.special[n] || {}; if (!q) { q = l[n] = []; if (!r.setup || r.setup.call(c, g, p, m) === !1) c.addEventListener ? c.addEventListener(n, m, !1) : c.attachEvent && c.attachEvent("on" + n, m) } r.add && (r.add.call(c, j), j.handler.guid || (j.handler.guid = f.guid)), q.push(j), d.event.global[n] = !0 } c = null } }, global: {}, remove: function (a, c, e, f) { if (a.nodeType !== 3 && a.nodeType !== 8) { e === !1 && (e = x); var g, h, i, j, k = 0, l, m, n, o, p, q, r, s = d.hasData(a) && d._data(a), t = s && s.events; if (!s || !t) return; c && c.type && (e = c.handler, c = c.type); if (!c || typeof c === "string" && c.charAt(0) === ".") { c = c || ""; for (h in t) d.event.remove(a, h + c); return } c = c.split(" "); while (h = c[k++]) { r = h, q = null, l = h.indexOf(".") < 0, m = [], l || (m = h.split("."), h = m.shift(), n = new RegExp("(^|\\.)" + d.map(m.slice(0).sort(), w).join("\\.(?:.*\\.)?") + "(\\.|$)")), p = t[h]; if (!p) continue; if (!e) { for (j = 0; j < p.length; j++) { q = p[j]; if (l || n.test(q.namespace)) d.event.remove(a, r, q.handler, j), p.splice(j--, 1) } continue } o = d.event.special[h] || {}; for (j = f || 0; j < p.length; j++) { q = p[j]; if (e.guid === q.guid) { if (l || n.test(q.namespace)) f == null && p.splice(j--, 1), o.remove && o.remove.call(a, q); if (f != null) break } } if (p.length === 0 || f != null && p.length === 1) (!o.teardown || o.teardown.call(a, m) === !1) && d.removeEvent(a, h, s.handle), g = null, delete t[h] } if (d.isEmptyObject(t)) { var u = s.handle; u && (u.elem = null), delete s.events, delete s.handle, d.isEmptyObject(s) && d.removeData(a, b, !0) } } }, trigger: function (a, c, e) { var f = a.type || a, g = arguments[3]; if (!g) { a = typeof a === "object" ? a[d.expando] ? a : d.extend(d.Event(f), a) : d.Event(f), f.indexOf("!") >= 0 && (a.type = f = f.slice(0, -1), a.exclusive = !0), e || (a.stopPropagation(), d.event.global[f] && d.each(d.cache, function () { var b = d.expando, e = this[b]; e && e.events && e.events[f] && d.event.trigger(a, c, e.handle.elem) })); if (!e || e.nodeType === 3 || e.nodeType === 8) return b; a.result = b, a.target = e, c = d.makeArray(c), c.unshift(a) } a.currentTarget = e; var h = d._data(e, "handle"); h && h.apply(e, c); var i = e.parentNode || e.ownerDocument; try { e && e.nodeName && d.noData[e.nodeName.toLowerCase()] || e["on" + f] && e["on" + f].apply(e, c) === !1 && (a.result = !1, a.preventDefault()) } catch (j) { } if (!a.isPropagationStopped() && i) d.event.trigger(a, c, i, !0); else if (!a.isDefaultPrevented()) { var k, l = a.target, m = f.replace(r, ""), n = d.nodeName(l, "a") && m === "click", o = d.event.special[m] || {}; if ((!o._default || o._default.call(e, a) === !1) && !n && !(l && l.nodeName && d.noData[l.nodeName.toLowerCase()])) { try { l[m] && (k = l["on" + m], k && (l["on" + m] = null), d.event.triggered = a.type, l[m]()) } catch (p) { } k && (l["on" + m] = k), d.event.triggered = b } } }, handle: function (c) { var e, f, g, h, i, j = [], k = d.makeArray(arguments); c = k[0] = d.event.fix(c || a.event), c.currentTarget = this, e = c.type.indexOf(".") < 0 && !c.exclusive, e || (g = c.type.split("."), c.type = g.shift(), j = g.slice(0).sort(), h = new RegExp("(^|\\.)" + j.join("\\.(?:.*\\.)?") + "(\\.|$)")), c.namespace = c.namespace || j.join("."), i = d._data(this, "events"), f = (i || {})[c.type]; if (i && f) { f = f.slice(0); for (var l = 0, m = f.length; l < m; l++) { var n = f[l]; if (e || h.test(n.namespace)) { c.handler = n.handler, c.data = n.data, c.handleObj = n; var o = n.handler.apply(this, k); o !== b && (c.result = o, o === !1 && (c.preventDefault(), c.stopPropagation())); if (c.isImmediatePropagationStopped()) break } } } return c.result }, props: "altKey attrChange attrName bubbles button cancelable charCode clientX clientY ctrlKey currentTarget data detail eventPhase fromElement handler keyCode layerX layerY metaKey newValue offsetX offsetY pageX pageY prevValue relatedNode relatedTarget screenX screenY shiftKey srcElement target toElement view wheelDelta which".split(" "), fix: function (a) { if (a[d.expando]) return a; var e = a; a = d.Event(e); for (var f = this.props.length, g; f;) g = this.props[--f], a[g] = e[g]; a.target || (a.target = a.srcElement || c), a.target.nodeType === 3 && (a.target = a.target.parentNode), !a.relatedTarget && a.fromElement && (a.relatedTarget = a.fromElement === a.target ? a.toElement : a.fromElement); if (a.pageX == null && a.clientX != null) { var h = c.documentElement, i = c.body; a.pageX = a.clientX + (h && h.scrollLeft || i && i.scrollLeft || 0) - (h && h.clientLeft || i && i.clientLeft || 0), a.pageY = a.clientY + (h && h.scrollTop || i && i.scrollTop || 0) - (h && h.clientTop || i && i.clientTop || 0) } a.which == null && (a.charCode != null || a.keyCode != null) && (a.which = a.charCode != null ? a.charCode : a.keyCode), !a.metaKey && a.ctrlKey && (a.metaKey = a.ctrlKey), !a.which && a.button !== b && (a.which = a.button & 1 ? 1 : a.button & 2 ? 3 : a.button & 4 ? 2 : 0); return a }, guid: 1e8, proxy: d.proxy, special: { ready: { setup: d.bindReady, teardown: d.noop }, live: { add: function (a) { d.event.add(this, H(a.origType, a.selector), d.extend({}, a, { handler: G, guid: a.handler.guid })) }, remove: function (a) { d.event.remove(this, H(a.origType, a.selector), a) } }, beforeunload: { setup: function (a, b, c) { d.isWindow(this) && (this.onbeforeunload = c) }, teardown: function (a, b) { this.onbeforeunload === b && (this.onbeforeunload = null) } } } }, d.removeEvent = c.removeEventListener ? function (a, b, c) { a.removeEventListener && a.removeEventListener(b, c, !1) } : function (a, b, c) { a.detachEvent && a.detachEvent("on" + b, c) }, d.Event = function (a) { if (!this.preventDefault) return new d.Event(a); a && a.type ? (this.originalEvent = a, this.type = a.type, this.isDefaultPrevented = a.defaultPrevented || a.returnValue === !1 || a.getPreventDefault && a.getPreventDefault() ? y : x) : this.type = a, this.timeStamp = d.now(), this[d.expando] = !0 }, d.Event.prototype = { preventDefault: function () { this.isDefaultPrevented = y; var a = this.originalEvent; a && (a.preventDefault ? a.preventDefault() : a.returnValue = !1) }, stopPropagation: function () { this.isPropagationStopped = y; var a = this.originalEvent; a && (a.stopPropagation && a.stopPropagation(), a.cancelBubble = !0) }, stopImmediatePropagation: function () { this.isImmediatePropagationStopped = y, this.stopPropagation() }, isDefaultPrevented: x, isPropagationStopped: x, isImmediatePropagationStopped: x }; var z = function (a) { var b = a.relatedTarget; try { if (b && b !== c && !b.parentNode) return; while (b && b !== this) b = b.parentNode; b !== this && (a.type = a.data, d.event.handle.apply(this, arguments)) } catch (e) { } }, A = function (a) { a.type = a.data, d.event.handle.apply(this, arguments) }; d.each({ mouseenter: "mouseover", mouseleave: "mouseout" }, function (a, b) { d.event.special[a] = { setup: function (c) { d.event.add(this, b, c && c.selector ? A : z, a) }, teardown: function (a) { d.event.remove(this, b, a && a.selector ? A : z) } } }), d.support.submitBubbles || (d.event.special.submit = { setup: function (a, b) { if (this.nodeName && this.nodeName.toLowerCase() !== "form") d.event.add(this, "click.specialSubmit", function (a) { var b = a.target, c = b.type; (c === "submit" || c === "image") && d(b).closest("form").length && E("submit", this, arguments) }), d.event.add(this, "keypress.specialSubmit", function (a) { var b = a.target, c = b.type; (c === "text" || c === "password") && d(b).closest("form").length && a.keyCode === 13 && E("submit", this, arguments) }); else return !1 }, teardown: function (a) { d.event.remove(this, ".specialSubmit") } }); if (!d.support.changeBubbles) { var B, C = function (a) { var b = a.type, c = a.value; b === "radio" || b === "checkbox" ? c = a.checked : b === "select-multiple" ? c = a.selectedIndex > -1 ? d.map(a.options, function (a) { return a.selected }).join("-") : "" : a.nodeName.toLowerCase() === "select" && (c = a.selectedIndex); return c }, D = function D(a) { var c = a.target, e, f; if (s.test(c.nodeName) && !c.readOnly) { e = d._data(c, "_change_data"), f = C(c), (a.type !== "focusout" || c.type !== "radio") && d._data(c, "_change_data", f); if (e === b || f === e) return; if (e != null || f) a.type = "change", a.liveFired = b, d.event.trigger(a, arguments[1], c) } }; d.event.special.change = { filters: { focusout: D, beforedeactivate: D, click: function (a) { var b = a.target, c = b.type; (c === "radio" || c === "checkbox" || b.nodeName.toLowerCase() === "select") && D.call(this, a) }, keydown: function (a) { var b = a.target, c = b.type; (a.keyCode === 13 && b.nodeName.toLowerCase() !== "textarea" || a.keyCode === 32 && (c === "checkbox" || c === "radio") || c === "select-multiple") && D.call(this, a) }, beforeactivate: function (a) { var b = a.target; d._data(b, "_change_data", C(b)) } }, setup: function (a, b) { if (this.type === "file") return !1; for (var c in B) d.event.add(this, c + ".specialChange", B[c]); return s.test(this.nodeName) }, teardown: function (a) { d.event.remove(this, ".specialChange"); return s.test(this.nodeName) } }, B = d.event.special.change.filters, B.focus = B.beforeactivate } c.addEventListener && d.each({ focus: "focusin", blur: "focusout" }, function (a, b) { function f(a) { var c = d.event.fix(a); c.type = b, c.originalEvent = {}, d.event.trigger(c, null, c.target), c.isDefaultPrevented() && a.preventDefault() } var e = 0; d.event.special[b] = { setup: function () { e++ === 0 && c.addEventListener(a, f, !0) }, teardown: function () { --e === 0 && c.removeEventListener(a, f, !0) } } }), d.each(["bind", "one"], function (a, c) { d.fn[c] = function (a, e, f) { if (typeof a === "object") { for (var g in a) this[c](g, e, a[g], f); return this } if (d.isFunction(e) || e === !1) f = e, e = b; var h = c === "one" ? d.proxy(f, function (a) { d(this).unbind(a, h); return f.apply(this, arguments) }) : f; if (a === "unload" && c !== "one") this.one(a, e, f); else for (var i = 0, j = this.length; i < j; i++) d.event.add(this[i], a, h, e); return this } }), d.fn.extend({ unbind: function (a, b) { if (typeof a !== "object" || a.preventDefault) for (var e = 0, f = this.length; e < f; e++) d.event.remove(this[e], a, b); else for (var c in a) this.unbind(c, a[c]); return this }, delegate: function (a, b, c, d) { return this.live(b, c, d, a) }, undelegate: function (a, b, c) { return arguments.length === 0 ? this.unbind("live") : this.die(b, null, c, a) }, trigger: function (a, b) { return this.each(function () { d.event.trigger(a, b, this) }) }, triggerHandler: function (a, b) { if (this[0]) { var c = d.Event(a); c.preventDefault(), c.stopPropagation(), d.event.trigger(c, b, this[0]); return c.result } }, toggle: function (a) { var b = arguments, c = 1; while (c < b.length) d.proxy(a, b[c++]); return this.click(d.proxy(a, function (e) { var f = (d._data(this, "lastToggle" + a.guid) || 0) % c; d._data(this, "lastToggle" + a.guid, f + 1), e.preventDefault(); return b[f].apply(this, arguments) || !1 })) }, hover: function (a, b) { return this.mouseenter(a).mouseleave(b || a) } }); var F = { focus: "focusin", blur: "focusout", mouseenter: "mouseover", mouseleave: "mouseout" }; d.each(["live", "die"], function (a, c) { d.fn[c] = function (a, e, f, g) { var h, i = 0, j, k, l, m = g || this.selector, n = g ? this : d(this.context); if (typeof a === "object" && !a.preventDefault) { for (var o in a) n[c](o, e, a[o], m); return this } d.isFunction(e) && (f = e, e = b), a = (a || "").split(" "); while ((h = a[i++]) != null) { j = r.exec(h), k = "", j && (k = j[0], h = h.replace(r, "")); if (h === "hover") { a.push("mouseenter" + k, "mouseleave" + k); continue } l = h, h === "focus" || h === "blur" ? (a.push(F[h] + k), h = h + k) : h = (F[h] || h) + k; if (c === "live") for (var p = 0, q = n.length; p < q; p++) d.event.add(n[p], "live." + H(h, m), { data: e, selector: m, handler: f, origType: h, origHandler: f, preType: l }); else n.unbind("live." + H(h, m), f) } return this } }), d.each("blur focus focusin focusout load resize scroll unload click dblclick mousedown mouseup mousemove mouseover mouseout mouseenter mouseleave change select submit keydown keypress keyup error".split(" "), function (a, b) { d.fn[b] = function (a, c) { c == null && (c = a, a = null); return arguments.length > 0 ? this.bind(b, a, c) : this.trigger(b) }, d.attrFn && (d.attrFn[b] = !0) }), function () { function u(a, b, c, d, e, f) { for (var g = 0, h = d.length; g < h; g++) { var i = d[g]; if (i) { var j = !1; i = i[a]; while (i) { if (i.sizcache === c) { j = d[i.sizset]; break } if (i.nodeType === 1) { f || (i.sizcache = c, i.sizset = g); if (typeof b !== "string") { if (i === b) { j = !0; break } } else if (k.filter(b, [i]).length > 0) { j = i; break } } i = i[a] } d[g] = j } } } function t(a, b, c, d, e, f) { for (var g = 0, h = d.length; g < h; g++) { var i = d[g]; if (i) { var j = !1; i = i[a]; while (i) { if (i.sizcache === c) { j = d[i.sizset]; break } i.nodeType === 1 && !f && (i.sizcache = c, i.sizset = g); if (i.nodeName.toLowerCase() === b) { j = i; break } i = i[a] } d[g] = j } } } var a = /((?:\((?:\([^()]+\)|[^()]+)+\)|\[(?:\[[^\[\]]*\]|['"][^'"]*['"]|[^\[\]'"]+)+\]|\\.|[^ >+~,(\[\\]+)+|[>+~])(\s*,\s*)?((?:.|\r|\n)*)/g, e = 0, f = Object.prototype.toString, g = !1, h = !0, i = /\\/g, j = /\W/;[0, 0].sort(function () { h = !1; return 0 }); var k = function (b, d, e, g) { e = e || [], d = d || c; var h = d; if (d.nodeType !== 1 && d.nodeType !== 9) return []; if (!b || typeof b !== "string") return e; var i, j, n, o, q, r, s, t, u = !0, w = k.isXML(d), x = [], y = b; do { a.exec(""), i = a.exec(y); if (i) { y = i[3], x.push(i[1]); if (i[2]) { o = i[3]; break } } } while (i); if (x.length > 1 && m.exec(b)) if (x.length === 2 && l.relative[x[0]]) j = v(x[0] + x[1], d); else { j = l.relative[x[0]] ? [d] : k(x.shift(), d); while (x.length) b = x.shift(), l.relative[b] && (b += x.shift()), j = v(b, j) } else { !g && x.length > 1 && d.nodeType === 9 && !w && l.match.ID.test(x[0]) && !l.match.ID.test(x[x.length - 1]) && (q = k.find(x.shift(), d, w), d = q.expr ? k.filter(q.expr, q.set)[0] : q.set[0]); if (d) { q = g ? { expr: x.pop(), set: p(g) } : k.find(x.pop(), x.length === 1 && (x[0] === "~" || x[0] === "+") && d.parentNode ? d.parentNode : d, w), j = q.expr ? k.filter(q.expr, q.set) : q.set, x.length > 0 ? n = p(j) : u = !1; while (x.length) r = x.pop(), s = r, l.relative[r] ? s = x.pop() : r = "", s == null && (s = d), l.relative[r](n, s, w) } else n = x = [] } n || (n = j), n || k.error(r || b); if (f.call(n) === "[object Array]") if (u) if (d && d.nodeType === 1) for (t = 0; n[t] != null; t++) n[t] && (n[t] === !0 || n[t].nodeType === 1 && k.contains(d, n[t])) && e.push(j[t]); else for (t = 0; n[t] != null; t++) n[t] && n[t].nodeType === 1 && e.push(j[t]); else e.push.apply(e, n); else p(n, e); o && (k(o, h, e, g), k.uniqueSort(e)); return e }; k.uniqueSort = function (a) { if (r) { g = h, a.sort(r); if (g) for (var b = 1; b < a.length; b++) a[b] === a[b - 1] && a.splice(b--, 1) } return a }, k.matches = function (a, b) { return k(a, null, null, b) }, k.matchesSelector = function (a, b) { return k(b, null, null, [a]).length > 0 }, k.find = function (a, b, c) { var d; if (!a) return []; for (var e = 0, f = l.order.length; e < f; e++) { var g, h = l.order[e]; if (g = l.leftMatch[h].exec(a)) { var j = g[1]; g.splice(1, 1); if (j.substr(j.length - 1) !== "\\") { g[1] = (g[1] || "").replace(i, ""), d = l.find[h](g, b, c); if (d != null) { a = a.replace(l.match[h], ""); break } } } } d || (d = typeof b.getElementsByTagName !== "undefined" ? b.getElementsByTagName("*") : []); return { set: d, expr: a } }, k.filter = function (a, c, d, e) { var f, g, h = a, i = [], j = c, m = c && c[0] && k.isXML(c[0]); while (a && c.length) { for (var n in l.filter) if ((f = l.leftMatch[n].exec(a)) != null && f[2]) { var o, p, q = l.filter[n], r = f[1]; g = !1, f.splice(1, 1); if (r.substr(r.length - 1) === "\\") continue; j === i && (i = []); if (l.preFilter[n]) { f = l.preFilter[n](f, j, d, i, e, m); if (f) { if (f === !0) continue } else g = o = !0 } if (f) for (var s = 0; (p = j[s]) != null; s++) if (p) { o = q(p, f, s, j); var t = e ^ !!o; d && o != null ? t ? g = !0 : j[s] = !1 : t && (i.push(p), g = !0) } if (o !== b) { d || (j = i), a = a.replace(l.match[n], ""); if (!g) return []; break } } if (a === h) if (g == null) k.error(a); else break; h = a } return j }, k.error = function (a) { throw "Syntax error, unrecognized expression: " + a }; var l = k.selectors = { order: ["ID", "NAME", "TAG"], match: { ID: /#((?:[\w\u00c0-\uFFFF\-]|\\.)+)/, CLASS: /\.((?:[\w\u00c0-\uFFFF\-]|\\.)+)/, NAME: /\[name=['"]*((?:[\w\u00c0-\uFFFF\-]|\\.)+)['"]*\]/, ATTR: /\[\s*((?:[\w\u00c0-\uFFFF\-]|\\.)+)\s*(?:(\S?=)\s*(?:(['"])(.*?)\3|(#?(?:[\w\u00c0-\uFFFF\-]|\\.)*)|)|)\s*\]/, TAG: /^((?:[\w\u00c0-\uFFFF\*\-]|\\.)+)/, CHILD: /:(only|nth|last|first)-child(?:\(\s*(even|odd|(?:[+\-]?\d+|(?:[+\-]?\d*)?n\s*(?:[+\-]\s*\d+)?))\s*\))?/, POS: /:(nth|eq|gt|lt|first|last|even|odd)(?:\((\d*)\))?(?=[^\-]|$)/, PSEUDO: /:((?:[\w\u00c0-\uFFFF\-]|\\.)+)(?:\((['"]?)((?:\([^\)]+\)|[^\(\)]*)+)\2\))?/ }, leftMatch: {}, attrMap: { "class": "className", "for": "htmlFor" }, attrHandle: { href: function (a) { return a.getAttribute("href") }, type: function (a) { return a.getAttribute("type") } }, relative: { "+": function (a, b) { var c = typeof b === "string", d = c && !j.test(b), e = c && !d; d && (b = b.toLowerCase()); for (var f = 0, g = a.length, h; f < g; f++) if (h = a[f]) { while ((h = h.previousSibling) && h.nodeType !== 1) { } a[f] = e || h && h.nodeName.toLowerCase() === b ? h || !1 : h === b } e && k.filter(b, a, !0) }, ">": function (a, b) { var c, d = typeof b === "string", e = 0, f = a.length; if (d && !j.test(b)) { b = b.toLowerCase(); for (; e < f; e++) { c = a[e]; if (c) { var g = c.parentNode; a[e] = g.nodeName.toLowerCase() === b ? g : !1 } } } else { for (; e < f; e++) c = a[e], c && (a[e] = d ? c.parentNode : c.parentNode === b); d && k.filter(b, a, !0) } }, "": function (a, b, c) { var d, f = e++, g = u; typeof b === "string" && !j.test(b) && (b = b.toLowerCase(), d = b, g = t), g("parentNode", b, f, a, d, c) }, "~": function (a, b, c) { var d, f = e++, g = u; typeof b === "string" && !j.test(b) && (b = b.toLowerCase(), d = b, g = t), g("previousSibling", b, f, a, d, c) } }, find: { ID: function (a, b, c) { if (typeof b.getElementById !== "undefined" && !c) { var d = b.getElementById(a[1]); return d && d.parentNode ? [d] : [] } }, NAME: function (a, b) { if (typeof b.getElementsByName !== "undefined") { var c = [], d = b.getElementsByName(a[1]); for (var e = 0, f = d.length; e < f; e++) d[e].getAttribute("name") === a[1] && c.push(d[e]); return c.length === 0 ? null : c } }, TAG: function (a, b) { if (typeof b.getElementsByTagName !== "undefined") return b.getElementsByTagName(a[1]) } }, preFilter: { CLASS: function (a, b, c, d, e, f) { a = " " + a[1].replace(i, "") + " "; if (f) return a; for (var g = 0, h; (h = b[g]) != null; g++) h && (e ^ (h.className && (" " + h.className + " ").replace(/[\t\n\r]/g, " ").indexOf(a) >= 0) ? c || d.push(h) : c && (b[g] = !1)); return !1 }, ID: function (a) { return a[1].replace(i, "") }, TAG: function (a, b) { return a[1].replace(i, "").toLowerCase() }, CHILD: function (a) { if (a[1] === "nth") { a[2] || k.error(a[0]), a[2] = a[2].replace(/^\+|\s*/g, ""); var b = /(-?)(\d*)(?:n([+\-]?\d*))?/.exec(a[2] === "even" && "2n" || a[2] === "odd" && "2n+1" || !/\D/.test(a[2]) && "0n+" + a[2] || a[2]); a[2] = b[1] + (b[2] || 1) - 0, a[3] = b[3] - 0 } else a[2] && k.error(a[0]); a[0] = e++; return a }, ATTR: function (a, b, c, d, e, f) { var g = a[1] = a[1].replace(i, ""); !f && l.attrMap[g] && (a[1] = l.attrMap[g]), a[4] = (a[4] || a[5] || "").replace(i, ""), a[2] === "~=" && (a[4] = " " + a[4] + " "); return a }, PSEUDO: function (b, c, d, e, f) { if (b[1] === "not") if ((a.exec(b[3]) || "").length > 1 || /^\w/.test(b[3])) b[3] = k(b[3], null, null, c); else { var g = k.filter(b[3], c, d, !0 ^ f); d || e.push.apply(e, g); return !1 } else if (l.match.POS.test(b[0]) || l.match.CHILD.test(b[0])) return !0; return b }, POS: function (a) { a.unshift(!0); return a } }, filters: { enabled: function (a) { return a.disabled === !1 && a.type !== "hidden" }, disabled: function (a) { return a.disabled === !0 }, checked: function (a) { return a.checked === !0 }, selected: function (a) { a.parentNode && a.parentNode.selectedIndex; return a.selected === !0 }, parent: function (a) { return !!a.firstChild }, empty: function (a) { return !a.firstChild }, has: function (a, b, c) { return !!k(c[3], a).length }, header: function (a) { return /h\d/i.test(a.nodeName) }, text: function (a) { var b = a.getAttribute("type"), c = a.type; return "text" === c && (b === c || b === null) }, radio: function (a) { return "radio" === a.type }, checkbox: function (a) { return "checkbox" === a.type }, file: function (a) { return "file" === a.type }, password: function (a) { return "password" === a.type }, submit: function (a) { return "submit" === a.type }, image: function (a) { return "image" === a.type }, reset: function (a) { return "reset" === a.type }, button: function (a) { return "button" === a.type || a.nodeName.toLowerCase() === "button" }, input: function (a) { return /input|select|textarea|button/i.test(a.nodeName) } }, setFilters: { first: function (a, b) { return b === 0 }, last: function (a, b, c, d) { return b === d.length - 1 }, even: function (a, b) { return b % 2 === 0 }, odd: function (a, b) { return b % 2 === 1 }, lt: function (a, b, c) { return b < c[3] - 0 }, gt: function (a, b, c) { return b > c[3] - 0 }, nth: function (a, b, c) { return c[3] - 0 === b }, eq: function (a, b, c) { return c[3] - 0 === b } }, filter: { PSEUDO: function (a, b, c, d) { var e = b[1], f = l.filters[e]; if (f) return f(a, c, b, d); if (e === "contains") return (a.textContent || a.innerText || k.getText([a]) || "").indexOf(b[3]) >= 0; if (e === "not") { var g = b[3]; for (var h = 0, i = g.length; h < i; h++) if (g[h] === a) return !1; return !0 } k.error(e) }, CHILD: function (a, b) { var c = b[1], d = a; switch (c) { case "only": case "first": while (d = d.previousSibling) if (d.nodeType === 1) return !1; if (c === "first") return !0; d = a; case "last": while (d = d.nextSibling) if (d.nodeType === 1) return !1; return !0; case "nth": var e = b[2], f = b[3]; if (e === 1 && f === 0) return !0; var g = b[0], h = a.parentNode; if (h && (h.sizcache !== g || !a.nodeIndex)) { var i = 0; for (d = h.firstChild; d; d = d.nextSibling) d.nodeType === 1 && (d.nodeIndex = ++i); h.sizcache = g } var j = a.nodeIndex - f; return e === 0 ? j === 0 : j % e === 0 && j / e >= 0 } }, ID: function (a, b) { return a.nodeType === 1 && a.getAttribute("id") === b }, TAG: function (a, b) { return b === "*" && a.nodeType === 1 || a.nodeName.toLowerCase() === b }, CLASS: function (a, b) { return (" " + (a.className || a.getAttribute("class")) + " ").indexOf(b) > -1 }, ATTR: function (a, b) { var c = b[1], d = l.attrHandle[c] ? l.attrHandle[c](a) : a[c] != null ? a[c] : a.getAttribute(c), e = d + "", f = b[2], g = b[4]; return d == null ? f === "!=" : f === "=" ? e === g : f === "*=" ? e.indexOf(g) >= 0 : f === "~=" ? (" " + e + " ").indexOf(g) >= 0 : g ? f === "!=" ? e !== g : f === "^=" ? e.indexOf(g) === 0 : f === "$=" ? e.substr(e.length - g.length) === g : f === "|=" ? e === g || e.substr(0, g.length + 1) === g + "-" : !1 : e && d !== !1 }, POS: function (a, b, c, d) { var e = b[2], f = l.setFilters[e]; if (f) return f(a, c, b, d) } } }, m = l.match.POS, n = function (a, b) { return "\\" + (b - 0 + 1) }; for (var o in l.match) l.match[o] = new RegExp(l.match[o].source + /(?![^\[]*\])(?![^\(]*\))/.source), l.leftMatch[o] = new RegExp(/(^(?:.|\r|\n)*?)/.source + l.match[o].source.replace(/\\(\d+)/g, n)); var p = function (a, b) { a = Array.prototype.slice.call(a, 0); if (b) { b.push.apply(b, a); return b } return a }; try { Array.prototype.slice.call(c.documentElement.childNodes, 0)[0].nodeType } catch (q) { p = function (a, b) { var c = 0, d = b || []; if (f.call(a) === "[object Array]") Array.prototype.push.apply(d, a); else if (typeof a.length === "number") for (var e = a.length; c < e; c++) d.push(a[c]); else for (; a[c]; c++) d.push(a[c]); return d } } var r, s; c.documentElement.compareDocumentPosition ? r = function (a, b) { if (a === b) { g = !0; return 0 } if (!a.compareDocumentPosition || !b.compareDocumentPosition) return a.compareDocumentPosition ? -1 : 1; return a.compareDocumentPosition(b) & 4 ? -1 : 1 } : (r = function (a, b) { var c, d, e = [], f = [], h = a.parentNode, i = b.parentNode, j = h; if (a === b) { g = !0; return 0 } if (h === i) return s(a, b); if (!h) return -1; if (!i) return 1; while (j) e.unshift(j), j = j.parentNode; j = i; while (j) f.unshift(j), j = j.parentNode; c = e.length, d = f.length; for (var k = 0; k < c && k < d; k++) if (e[k] !== f[k]) return s(e[k], f[k]); return k === c ? s(a, f[k], -1) : s(e[k], b, 1) }, s = function (a, b, c) { if (a === b) return c; var d = a.nextSibling; while (d) { if (d === b) return -1; d = d.nextSibling } return 1 }), k.getText = function (a) { var b = "", c; for (var d = 0; a[d]; d++) c = a[d], c.nodeType === 3 || c.nodeType === 4 ? b += c.nodeValue : c.nodeType !== 8 && (b += k.getText(c.childNodes)); return b }, function () { var a = c.createElement("div"), d = "script" + (new Date).getTime(), e = c.documentElement; a.innerHTML = "<a name='" + d + "'/>", e.insertBefore(a, e.firstChild), c.getElementById(d) && (l.find.ID = function (a, c, d) { if (typeof c.getElementById !== "undefined" && !d) { var e = c.getElementById(a[1]); return e ? e.id === a[1] || typeof e.getAttributeNode !== "undefined" && e.getAttributeNode("id").nodeValue === a[1] ? [e] : b : [] } }, l.filter.ID = function (a, b) { var c = typeof a.getAttributeNode !== "undefined" && a.getAttributeNode("id"); return a.nodeType === 1 && c && c.nodeValue === b }), e.removeChild(a), e = a = null }(), function () { var a = c.createElement("div"); a.appendChild(c.createComment("")), a.getElementsByTagName("*").length > 0 && (l.find.TAG = function (a, b) { var c = b.getElementsByTagName(a[1]); if (a[1] === "*") { var d = []; for (var e = 0; c[e]; e++) c[e].nodeType === 1 && d.push(c[e]); c = d } return c }), a.innerHTML = "<a href='#'></a>", a.firstChild && typeof a.firstChild.getAttribute !== "undefined" && a.firstChild.getAttribute("href") !== "#" && (l.attrHandle.href = function (a) { return a.getAttribute("href", 2) }), a = null }(), c.querySelectorAll && function () { var a = k, b = c.createElement("div"), d = "__sizzle__"; b.innerHTML = "<p class='TEST'></p>"; if (!b.querySelectorAll || b.querySelectorAll(".TEST").length !== 0) { k = function (b, e, f, g) { e = e || c; if (!g && !k.isXML(e)) { var h = /^(\w+$)|^\.([\w\-]+$)|^#([\w\-]+$)/.exec(b); if (h && (e.nodeType === 1 || e.nodeType === 9)) { if (h[1]) return p(e.getElementsByTagName(b), f); if (h[2] && l.find.CLASS && e.getElementsByClassName) return p(e.getElementsByClassName(h[2]), f) } if (e.nodeType === 9) { if (b === "body" && e.body) return p([e.body], f); if (h && h[3]) { var i = e.getElementById(h[3]); if (!i || !i.parentNode) return p([], f); if (i.id === h[3]) return p([i], f) } try { return p(e.querySelectorAll(b), f) } catch (j) { } } else if (e.nodeType === 1 && e.nodeName.toLowerCase() !== "object") { var m = e, n = e.getAttribute("id"), o = n || d, q = e.parentNode, r = /^\s*[+~]/.test(b); n ? o = o.replace(/'/g, "\\$&") : e.setAttribute("id", o), r && q && (e = e.parentNode); try { if (!r || q) return p(e.querySelectorAll("[id='" + o + "'] " + b), f) } catch (s) { } finally { n || m.removeAttribute("id") } } } return a(b, e, f, g) }; for (var e in a) k[e] = a[e]; b = null } }(), function () { var a = c.documentElement, b = a.matchesSelector || a.mozMatchesSelector || a.webkitMatchesSelector || a.msMatchesSelector; if (b) { var d = !b.call(c.createElement("div"), "div"), e = !1; try { b.call(c.documentElement, "[test!='']:sizzle") } catch (f) { e = !0 } k.matchesSelector = function (a, c) { c = c.replace(/\=\s*([^'"\]]*)\s*\]/g, "='$1']"); if (!k.isXML(a)) try { if (e || !l.match.PSEUDO.test(c) && !/!=/.test(c)) { var f = b.call(a, c); if (f || !d || a.document && a.document.nodeType !== 11) return f } } catch (g) { } return k(c, null, null, [a]).length > 0 } } }(), function () { var a = c.createElement("div"); a.innerHTML = "<div class='test e'></div><div class='test'></div>"; if (a.getElementsByClassName && a.getElementsByClassName("e").length !== 0) { a.lastChild.className = "e"; if (a.getElementsByClassName("e").length === 1) return; l.order.splice(1, 0, "CLASS"), l.find.CLASS = function (a, b, c) { if (typeof b.getElementsByClassName !== "undefined" && !c) return b.getElementsByClassName(a[1]) }, a = null } }(), c.documentElement.contains ? k.contains = function (a, b) { return a !== b && (a.contains ? a.contains(b) : !0) } : c.documentElement.compareDocumentPosition ? k.contains = function (a, b) { return !!(a.compareDocumentPosition(b) & 16) } : k.contains = function () { return !1 }, k.isXML = function (a) { var b = (a ? a.ownerDocument || a : 0).documentElement; return b ? b.nodeName !== "HTML" : !1 }; var v = function (a, b) { var c, d = [], e = "", f = b.nodeType ? [b] : b; while (c = l.match.PSEUDO.exec(a)) e += c[0], a = a.replace(l.match.PSEUDO, ""); a = l.relative[a] ? a + "*" : a; for (var g = 0, h = f.length; g < h; g++) k(a, f[g], d); return k.filter(e, d) }; d.find = k, d.expr = k.selectors, d.expr[":"] = d.expr.filters, d.unique = k.uniqueSort, d.text = k.getText, d.isXMLDoc = k.isXML, d.contains = k.contains }(); var I = /Until$/, J = /^(?:parents|prevUntil|prevAll)/, K = /,/, L = /^.[^:#\[\.,]*$/, M = Array.prototype.slice, N = d.expr.match.POS, O = { children: !0, contents: !0, next: !0, prev: !0 }; d.fn.extend({ find: function (a) { var b = this.pushStack("", "find", a), c = 0; for (var e = 0, f = this.length; e < f; e++) { c = b.length, d.find(a, this[e], b); if (e > 0) for (var g = c; g < b.length; g++) for (var h = 0; h < c; h++) if (b[h] === b[g]) { b.splice(g--, 1); break } } return b }, has: function (a) { var b = d(a); return this.filter(function () { for (var a = 0, c = b.length; a < c; a++) if (d.contains(this, b[a])) return !0 }) }, not: function (a) { return this.pushStack(Q(this, a, !1), "not", a) }, filter: function (a) { return this.pushStack(Q(this, a, !0), "filter", a) }, is: function (a) { return !!a && d.filter(a, this).length > 0 }, closest: function (a, b) { var c = [], e, f, g = this[0]; if (d.isArray(a)) { var h, i, j = {}, k = 1; if (g && a.length) { for (e = 0, f = a.length; e < f; e++) i = a[e], j[i] || (j[i] = d.expr.match.POS.test(i) ? d(i, b || this.context) : i); while (g && g.ownerDocument && g !== b) { for (i in j) h = j[i], (h.jquery ? h.index(g) > -1 : d(g).is(h)) && c.push({ selector: i, elem: g, level: k }); g = g.parentNode, k++ } } return c } var l = N.test(a) ? d(a, b || this.context) : null; for (e = 0, f = this.length; e < f; e++) { g = this[e]; while (g) { if (l ? l.index(g) > -1 : d.find.matchesSelector(g, a)) { c.push(g); break } g = g.parentNode; if (!g || !g.ownerDocument || g === b) break } } c = c.length > 1 ? d.unique(c) : c; return this.pushStack(c, "closest", a) }, index: function (a) { if (!a || typeof a === "string") return d.inArray(this[0], a ? d(a) : this.parent().children()); return d.inArray(a.jquery ? a[0] : a, this) }, add: function (a, b) { var c = typeof a === "string" ? d(a, b) : d.makeArray(a), e = d.merge(this.get(), c); return this.pushStack(P(c[0]) || P(e[0]) ? e : d.unique(e)) }, andSelf: function () { return this.add(this.prevObject) } }), d.each({ parent: function (a) { var b = a.parentNode; return b && b.nodeType !== 11 ? b : null }, parents: function (a) { return d.dir(a, "parentNode") }, parentsUntil: function (a, b, c) { return d.dir(a, "parentNode", c) }, next: function (a) { return d.nth(a, 2, "nextSibling") }, prev: function (a) { return d.nth(a, 2, "previousSibling") }, nextAll: function (a) { return d.dir(a, "nextSibling") }, prevAll: function (a) { return d.dir(a, "previousSibling") }, nextUntil: function (a, b, c) { return d.dir(a, "nextSibling", c) }, prevUntil: function (a, b, c) { return d.dir(a, "previousSibling", c) }, siblings: function (a) { return d.sibling(a.parentNode.firstChild, a) }, children: function (a) { return d.sibling(a.firstChild) }, contents: function (a) { return d.nodeName(a, "iframe") ? a.contentDocument || a.contentWindow.document : d.makeArray(a.childNodes) } }, function (a, b) { d.fn[a] = function (c, e) { var f = d.map(this, b, c), g = M.call(arguments); I.test(a) || (e = c), e && typeof e === "string" && (f = d.filter(e, f)), f = this.length > 1 && !O[a] ? d.unique(f) : f, (this.length > 1 || K.test(e)) && J.test(a) && (f = f.reverse()); return this.pushStack(f, a, g.join(",")) } }), d.extend({ filter: function (a, b, c) { c && (a = ":not(" + a + ")"); return b.length === 1 ? d.find.matchesSelector(b[0], a) ? [b[0]] : [] : d.find.matches(a, b) }, dir: function (a, c, e) { var f = [], g = a[c]; while (g && g.nodeType !== 9 && (e === b || g.nodeType !== 1 || !d(g).is(e))) g.nodeType === 1 && f.push(g), g = g[c]; return f }, nth: function (a, b, c, d) { b = b || 1; var e = 0; for (; a; a = a[c]) if (a.nodeType === 1 && ++e === b) break; return a }, sibling: function (a, b) { var c = []; for (; a; a = a.nextSibling) a.nodeType === 1 && a !== b && c.push(a); return c } }); var R = / jQuery\d+="(?:\d+|null)"/g, S = /^\s+/, T = /<(?!area|br|col|embed|hr|img|input|link|meta|param)(([\w:]+)[^>]*)\/>/ig, U = /<([\w:]+)/, V = /<tbody/i, W = /<|&#?\w+;/, X = /<(?:script|object|embed|option|style)/i, Y = /checked\s*(?:[^=]|=\s*.checked.)/i, Z = { option: [1, "<select multiple='multiple'>", "</select>"], legend: [1, "<fieldset>", "</fieldset>"], thead: [1, "<table>", "</table>"], tr: [2, "<table><tbody>", "</tbody></table>"], td: [3, "<table><tbody><tr>", "</tr></tbody></table>"], col: [2, "<table><tbody></tbody><colgroup>", "</colgroup></table>"], area: [1, "<map>", "</map>"], _default: [0, "", ""] }; Z.optgroup = Z.option, Z.tbody = Z.tfoot = Z.colgroup = Z.caption = Z.thead, Z.th = Z.td, d.support.htmlSerialize || (Z._default = [1, "div<div>", "</div>"]), d.fn.extend({ text: function (a) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c.text(a.call(this, b, c.text())) }); if (typeof a !== "object" && a !== b) return this.empty().append((this[0] && this[0].ownerDocument || c).createTextNode(a)); return d.text(this) }, wrapAll: function (a) { if (d.isFunction(a)) return this.each(function (b) { d(this).wrapAll(a.call(this, b)) }); if (this[0]) { var b = d(a, this[0].ownerDocument).eq(0).clone(!0); this[0].parentNode && b.insertBefore(this[0]), b.map(function () { var a = this; while (a.firstChild && a.firstChild.nodeType === 1) a = a.firstChild; return a }).append(this) } return this }, wrapInner: function (a) { if (d.isFunction(a)) return this.each(function (b) { d(this).wrapInner(a.call(this, b)) }); return this.each(function () { var b = d(this), c = b.contents(); c.length ? c.wrapAll(a) : b.append(a) }) }, wrap: function (a) { return this.each(function () { d(this).wrapAll(a) }) }, unwrap: function () { return this.parent().each(function () { d.nodeName(this, "body") || d(this).replaceWith(this.childNodes) }).end() }, append: function () { return this.domManip(arguments, !0, function (a) { this.nodeType === 1 && this.appendChild(a) }) }, prepend: function () { return this.domManip(arguments, !0, function (a) { this.nodeType === 1 && this.insertBefore(a, this.firstChild) }) }, before: function () { if (this[0] && this[0].parentNode) return this.domManip(arguments, !1, function (a) { this.parentNode.insertBefore(a, this) }); if (arguments.length) { var a = d(arguments[0]); a.push.apply(a, this.toArray()); return this.pushStack(a, "before", arguments) } }, after: function () { if (this[0] && this[0].parentNode) return this.domManip(arguments, !1, function (a) { this.parentNode.insertBefore(a, this.nextSibling) }); if (arguments.length) { var a = this.pushStack(this, "after", arguments); a.push.apply(a, d(arguments[0]).toArray()); return a } }, remove: function (a, b) { for (var c = 0, e; (e = this[c]) != null; c++) if (!a || d.filter(a, [e]).length) !b && e.nodeType === 1 && (d.cleanData(e.getElementsByTagName("*")), d.cleanData([e])), e.parentNode && e.parentNode.removeChild(e); return this }, empty: function () { for (var a = 0, b; (b = this[a]) != null; a++) { b.nodeType === 1 && d.cleanData(b.getElementsByTagName("*")); while (b.firstChild) b.removeChild(b.firstChild) } return this }, clone: function (a, b) { a = a == null ? !1 : a, b = b == null ? a : b; return this.map(function () { return d.clone(this, a, b) }) }, html: function (a) { if (a === b) return this[0] && this[0].nodeType === 1 ? this[0].innerHTML.replace(R, "") : null; if (typeof a !== "string" || X.test(a) || !d.support.leadingWhitespace && S.test(a) || Z[(U.exec(a) || ["", ""])[1].toLowerCase()]) d.isFunction(a) ? this.each(function (b) { var c = d(this); c.html(a.call(this, b, c.html())) }) : this.empty().append(a); else { a = a.replace(T, "<$1></$2>"); try { for (var c = 0, e = this.length; c < e; c++) this[c].nodeType === 1 && (d.cleanData(this[c].getElementsByTagName("*")), this[c].innerHTML = a) } catch (f) { this.empty().append(a) } } return this }, replaceWith: function (a) { if (this[0] && this[0].parentNode) { if (d.isFunction(a)) return this.each(function (b) { var c = d(this), e = c.html(); c.replaceWith(a.call(this, b, e)) }); typeof a !== "string" && (a = d(a).detach()); return this.each(function () { var b = this.nextSibling, c = this.parentNode; d(this).remove(), b ? d(b).before(a) : d(c).append(a) }) } return this.length ? this.pushStack(d(d.isFunction(a) ? a() : a), "replaceWith", a) : this }, detach: function (a) { return this.remove(a, !0) }, domManip: function (a, c, e) { var f, g, h, i, j = a[0], k = []; if (!d.support.checkClone && arguments.length === 3 && typeof j === "string" && Y.test(j)) return this.each(function () { d(this).domManip(a, c, e, !0) }); if (d.isFunction(j)) return this.each(function (f) { var g = d(this); a[0] = j.call(this, f, c ? g.html() : b), g.domManip(a, c, e) }); if (this[0]) { i = j && j.parentNode, d.support.parentNode && i && i.nodeType === 11 && i.childNodes.length === this.length ? f = { fragment: i } : f = d.buildFragment(a, this, k), h = f.fragment, h.childNodes.length === 1 ? g = h = h.firstChild : g = h.firstChild; if (g) { c = c && d.nodeName(g, "tr"); for (var l = 0, m = this.length, n = m - 1; l < m; l++) e.call(c ? $(this[l], g) : this[l], f.cacheable || m > 1 && l < n ? d.clone(h, !0, !0) : h) } k.length && d.each(k, bc) } return this } }), d.buildFragment = function (a, b, e) { var f, g, h, i = b && b[0] ? b[0].ownerDocument || b[0] : c; a.length === 1 && typeof a[0] === "string" && a[0].length < 512 && i === c && a[0].charAt(0) === "<" && !X.test(a[0]) && (d.support.checkClone || !Y.test(a[0])) && (g = !0, h = d.fragments[a[0]], h && (h !== 1 && (f = h))), f || (f = i.createDocumentFragment(), d.clean(a, i, f, e)), g && (d.fragments[a[0]] = h ? f : 1); return { fragment: f, cacheable: g } }, d.fragments = {}, d.each({ appendTo: "append", prependTo: "prepend", insertBefore: "before", insertAfter: "after", replaceAll: "replaceWith" }, function (a, b) { d.fn[a] = function (c) { var e = [], f = d(c), g = this.length === 1 && this[0].parentNode; if (g && g.nodeType === 11 && g.childNodes.length === 1 && f.length === 1) { f[b](this[0]); return this } for (var h = 0, i = f.length; h < i; h++) { var j = (h > 0 ? this.clone(!0) : this).get(); d(f[h])[b](j), e = e.concat(j) } return this.pushStack(e, a, f.selector) } }), d.extend({ clone: function (a, b, c) { var e = a.cloneNode(!0), f, g, h; if ((!d.support.noCloneEvent || !d.support.noCloneChecked) && (a.nodeType === 1 || a.nodeType === 11) && !d.isXMLDoc(a)) { ba(a, e), f = bb(a), g = bb(e); for (h = 0; f[h]; ++h) ba(f[h], g[h]) } if (b) { _(a, e); if (c) { f = bb(a), g = bb(e); for (h = 0; f[h]; ++h) _(f[h], g[h]) } } return e }, clean: function (a, b, e, f) { b = b || c, typeof b.createElement === "undefined" && (b = b.ownerDocument || b[0] && b[0].ownerDocument || c); var g = []; for (var h = 0, i; (i = a[h]) != null; h++) { typeof i === "number" && (i += ""); if (!i) continue; if (typeof i !== "string" || W.test(i)) { if (typeof i === "string") { i = i.replace(T, "<$1></$2>"); var j = (U.exec(i) || ["", ""])[1].toLowerCase(), k = Z[j] || Z._default, l = k[0], m = b.createElement("div"); m.innerHTML = k[1] + i + k[2]; while (l--) m = m.lastChild; if (!d.support.tbody) { var n = V.test(i), o = j === "table" && !n ? m.firstChild && m.firstChild.childNodes : k[1] === "<table>" && !n ? m.childNodes : []; for (var p = o.length - 1; p >= 0; --p) d.nodeName(o[p], "tbody") && !o[p].childNodes.length && o[p].parentNode.removeChild(o[p]) } !d.support.leadingWhitespace && S.test(i) && m.insertBefore(b.createTextNode(S.exec(i)[0]), m.firstChild), i = m.childNodes } } else i = b.createTextNode(i); i.nodeType ? g.push(i) : g = d.merge(g, i) } if (e) for (h = 0; g[h]; h++) !f || !d.nodeName(g[h], "script") || g[h].type && g[h].type.toLowerCase() !== "text/javascript" ? (g[h].nodeType === 1 && g.splice.apply(g, [h + 1, 0].concat(d.makeArray(g[h].getElementsByTagName("script")))), e.appendChild(g[h])) : f.push(g[h].parentNode ? g[h].parentNode.removeChild(g[h]) : g[h]); return g }, cleanData: function (a) { var b, c, e = d.cache, f = d.expando, g = d.event.special, h = d.support.deleteExpando; for (var i = 0, j; (j = a[i]) != null; i++) { if (j.nodeName && d.noData[j.nodeName.toLowerCase()]) continue; c = j[d.expando]; if (c) { b = e[c] && e[c][f]; if (b && b.events) { for (var k in b.events) g[k] ? d.event.remove(j, k) : d.removeEvent(j, k, b.handle); b.handle && (b.handle.elem = null) } h ? delete j[d.expando] : j.removeAttribute && j.removeAttribute(d.expando), delete e[c] } } } }); var bd = /alpha\([^)]*\)/i, be = /opacity=([^)]*)/, bf = /-([a-z])/ig, bg = /([A-Z]|^ms)/g, bh = /^-?\d+(?:px)?$/i, bi = /^-?\d/, bj = { position: "absolute", visibility: "hidden", display: "block" }, bk = ["Left", "Right"], bl = ["Top", "Bottom"], bm, bn, bo, bp = function (a, b) { return b.toUpperCase() }; d.fn.css = function (a, c) { if (arguments.length === 2 && c === b) return this; return d.access(this, a, c, !0, function (a, c, e) { return e !== b ? d.style(a, c, e) : d.css(a, c) }) }, d.extend({ cssHooks: { opacity: { get: function (a, b) { if (b) { var c = bm(a, "opacity", "opacity"); return c === "" ? "1" : c } return a.style.opacity } } }, cssNumber: { zIndex: !0, fontWeight: !0, opacity: !0, zoom: !0, lineHeight: !0 }, cssProps: { "float": d.support.cssFloat ? "cssFloat" : "styleFloat" }, style: function (a, c, e, f) { if (a && a.nodeType !== 3 && a.nodeType !== 8 && a.style) { var g, h = d.camelCase(c), i = a.style, j = d.cssHooks[h]; c = d.cssProps[h] || h; if (e === b) { if (j && "get" in j && (g = j.get(a, !1, f)) !== b) return g; return i[c] } if (typeof e === "number" && isNaN(e) || e == null) return; typeof e === "number" && !d.cssNumber[h] && (e += "px"); if (!j || !("set" in j) || (e = j.set(a, e)) !== b) try { i[c] = e } catch (k) { } } }, css: function (a, c, e) { var f, g = d.camelCase(c), h = d.cssHooks[g]; c = d.cssProps[g] || g; if (h && "get" in h && (f = h.get(a, !0, e)) !== b) return f; if (bm) return bm(a, c, g) }, swap: function (a, b, c) { var d = {}; for (var e in b) d[e] = a.style[e], a.style[e] = b[e]; c.call(a); for (e in b) a.style[e] = d[e] }, camelCase: function (a) { return a.replace(bf, bp) } }), d.curCSS = d.css, d.each(["height", "width"], function (a, b) { d.cssHooks[b] = { get: function (a, c, e) { var f; if (c) { a.offsetWidth !== 0 ? f = bq(a, b, e) : d.swap(a, bj, function () { f = bq(a, b, e) }); if (f <= 0) { f = bm(a, b, b), f === "0px" && bo && (f = bo(a, b, b)); if (f != null) return f === "" || f === "auto" ? "0px" : f } if (f < 0 || f == null) { f = a.style[b]; return f === "" || f === "auto" ? "0px" : f } return typeof f === "string" ? f : f + "px" } }, set: function (a, b) { if (!bh.test(b)) return b; b = parseFloat(b); if (b >= 0) return b + "px" } } }), d.support.opacity || (d.cssHooks.opacity = { get: function (a, b) { return be.test((b && a.currentStyle ? a.currentStyle.filter : a.style.filter) || "") ? parseFloat(RegExp.$1) / 100 + "" : b ? "1" : "" }, set: function (a, b) { var c = a.style; c.zoom = 1; var e = d.isNaN(b) ? "" : "alpha(opacity=" + b * 100 + ")", f = c.filter || ""; c.filter = bd.test(f) ? f.replace(bd, e) : c.filter + " " + e } }), d(function () { d.support.reliableMarginRight || (d.cssHooks.marginRight = { get: function (a, b) { var c; d.swap(a, { display: "inline-block" }, function () { b ? c = bm(a, "margin-right", "marginRight") : c = a.style.marginRight }); return c } }) }), c.defaultView && c.defaultView.getComputedStyle && (bn = function (a, c, e) { var f, g, h; e = e.replace(bg, "-$1").toLowerCase(); if (!(g = a.ownerDocument.defaultView)) return b; if (h = g.getComputedStyle(a, null)) f = h.getPropertyValue(e), f === "" && !d.contains(a.ownerDocument.documentElement, a) && (f = d.style(a, e)); return f }), c.documentElement.currentStyle && (bo = function (a, b) { var c, d = a.currentStyle && a.currentStyle[b], e = a.runtimeStyle && a.runtimeStyle[b], f = a.style; !bh.test(d) && bi.test(d) && (c = f.left, e && (a.runtimeStyle.left = a.currentStyle.left), f.left = b === "fontSize" ? "1em" : d || 0, d = f.pixelLeft + "px", f.left = c, e && (a.runtimeStyle.left = e)); return d === "" ? "auto" : d }), bm = bn || bo, d.expr && d.expr.filters && (d.expr.filters.hidden = function (a) { var b = a.offsetWidth, c = a.offsetHeight; return b === 0 && c === 0 || !d.support.reliableHiddenOffsets && (a.style.display || d.css(a, "display")) === "none" }, d.expr.filters.visible = function (a) { return !d.expr.filters.hidden(a) }); var br = /%20/g, bs = /\[\]$/, bt = /\r?\n/g, bu = /#.*$/, bv = /^(.*?):[ \t]*([^\r\n]*)\r?$/mg, bw = /^(?:color|date|datetime|email|hidden|month|number|password|range|search|tel|text|time|url|week)$/i, bx = /^(?:about|app|app\-storage|.+\-extension|file|widget):$/, by = /^(?:GET|HEAD)$/, bz = /^\/\//, bA = /\?/, bB = /<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi, bC = /^(?:select|textarea)/i, bD = /\s+/, bE = /([?&])_=[^&]*/, bF = /(^|\-)([a-z])/g, bG = function (a, b, c) { return b + c.toUpperCase() }, bH = /^([\w\+\.\-]+:)(?:\/\/([^\/?#:]*)(?::(\d+))?)?/, bI = d.fn.load, bJ = {}, bK = {}, bL, bM; try { bL = c.location.href } catch (bN) { bL = c.createElement("a"), bL.href = "", bL = bL.href } bM = bH.exec(bL.toLowerCase()) || [], d.fn.extend({ load: function (a, c, e) { if (typeof a !== "string" && bI) return bI.apply(this, arguments); if (!this.length) return this; var f = a.indexOf(" "); if (f >= 0) { var g = a.slice(f, a.length); a = a.slice(0, f) } var h = "GET"; c && (d.isFunction(c) ? (e = c, c = b) : typeof c === "object" && (c = d.param(c, d.ajaxSettings.traditional), h = "POST")); var i = this; d.ajax({ url: a, type: h, dataType: "html", data: c, complete: function (a, b, c) { c = a.responseText, a.isResolved() && (a.done(function (a) { c = a }), i.html(g ? d("<div>").append(c.replace(bB, "")).find(g) : c)), e && i.each(e, [c, b, a]) } }); return this }, serialize: function () { return d.param(this.serializeArray()) }, serializeArray: function () { return this.map(function () { return this.elements ? d.makeArray(this.elements) : this }).filter(function () { return this.name && !this.disabled && (this.checked || bC.test(this.nodeName) || bw.test(this.type)) }).map(function (a, b) { var c = d(this).val(); return c == null ? null : d.isArray(c) ? d.map(c, function (a, c) { return { name: b.name, value: a.replace(bt, "\r\n") } }) : { name: b.name, value: c.replace(bt, "\r\n") } }).get() } }), d.each("ajaxStart ajaxStop ajaxComplete ajaxError ajaxSuccess ajaxSend".split(" "), function (a, b) { d.fn[b] = function (a) { return this.bind(b, a) } }), d.each(["get", "post"], function (a, c) { d[c] = function (a, e, f, g) { d.isFunction(e) && (g = g || f, f = e, e = b); return d.ajax({ type: c, url: a, data: e, success: f, dataType: g }) } }), d.extend({ getScript: function (a, c) { return d.get(a, b, c, "script") }, getJSON: function (a, b, c) { return d.get(a, b, c, "json") }, ajaxSetup: function (a, b) { b ? d.extend(!0, a, d.ajaxSettings, b) : (b = a, a = d.extend(!0, d.ajaxSettings, b)); for (var c in { context: 1, url: 1 }) c in b ? a[c] = b[c] : c in d.ajaxSettings && (a[c] = d.ajaxSettings[c]); return a }, ajaxSettings: { url: bL, isLocal: bx.test(bM[1]), global: !0, type: "GET", contentType: "application/x-www-form-urlencoded", processData: !0, async: !0, accepts: { xml: "application/xml, text/xml", html: "text/html", text: "text/plain", json: "application/json, text/javascript", "*": "*/*" }, contents: { xml: /xml/, html: /html/, json: /json/ }, responseFields: { xml: "responseXML", text: "responseText" }, converters: { "* text": a.String, "text html": !0, "text json": d.parseJSON, "text xml": d.parseXML } }, ajaxPrefilter: bO(bJ), ajaxTransport: bO(bK), ajax: function (a, c) { function v(a, c, l, n) { if (r !== 2) { r = 2, p && clearTimeout(p), o = b, m = n || "", u.readyState = a ? 4 : 0; var q, t, v, w = l ? bR(e, u, l) : b, x, y; if (a >= 200 && a < 300 || a === 304) { if (e.ifModified) { if (x = u.getResponseHeader("Last-Modified")) d.lastModified[k] = x; if (y = u.getResponseHeader("Etag")) d.etag[k] = y } if (a === 304) c = "notmodified", q = !0; else try { t = bS(e, w), c = "success", q = !0 } catch (z) { c = "parsererror", v = z } } else { v = c; if (!c || a) c = "error", a < 0 && (a = 0) } u.status = a, u.statusText = c, q ? h.resolveWith(f, [t, c, u]) : h.rejectWith(f, [u, c, v]), u.statusCode(j), j = b, s && g.trigger("ajax" + (q ? "Success" : "Error"), [u, e, q ? t : v]), i.resolveWith(f, [u, c]), s && (g.trigger("ajaxComplete", [u, e]), --d.active || d.event.trigger("ajaxStop")) } } typeof a === "object" && (c = a, a = b), c = c || {}; var e = d.ajaxSetup({}, c), f = e.context || e, g = f !== e && (f.nodeType || f instanceof d) ? d(f) : d.event, h = d.Deferred(), i = d._Deferred(), j = e.statusCode || {}, k, l = {}, m, n, o, p, q, r = 0, s, t, u = { readyState: 0, setRequestHeader: function (a, b) { r || (l[a.toLowerCase().replace(bF, bG)] = b); return this }, getAllResponseHeaders: function () { return r === 2 ? m : null }, getResponseHeader: function (a) { var c; if (r === 2) { if (!n) { n = {}; while (c = bv.exec(m)) n[c[1].toLowerCase()] = c[2] } c = n[a.toLowerCase()] } return c === b ? null : c }, overrideMimeType: function (a) { r || (e.mimeType = a); return this }, abort: function (a) { a = a || "abort", o && o.abort(a), v(0, a); return this } }; h.promise(u), u.success = u.done, u.error = u.fail, u.complete = i.done, u.statusCode = function (a) { if (a) { var b; if (r < 2) for (b in a) j[b] = [j[b], a[b]]; else b = a[u.status], u.then(b, b) } return this }, e.url = ((a || e.url) + "").replace(bu, "").replace(bz, bM[1] + "//"), e.dataTypes = d.trim(e.dataType || "*").toLowerCase().split(bD), e.crossDomain == null && (q = bH.exec(e.url.toLowerCase()), e.crossDomain = q && (q[1] != bM[1] || q[2] != bM[2] || (q[3] || (q[1] === "http:" ? 80 : 443)) != (bM[3] || (bM[1] === "http:" ? 80 : 443)))), e.data && e.processData && typeof e.data !== "string" && (e.data = d.param(e.data, e.traditional)), bP(bJ, e, c, u); if (r === 2) return !1; s = e.global, e.type = e.type.toUpperCase(), e.hasContent = !by.test(e.type), s && d.active++ === 0 && d.event.trigger("ajaxStart"); if (!e.hasContent) { e.data && (e.url += (bA.test(e.url) ? "&" : "?") + e.data), k = e.url; if (e.cache === !1) { var w = d.now(), x = e.url.replace(bE, "$1_=" + w); e.url = x + (x === e.url ? (bA.test(e.url) ? "&" : "?") + "_=" + w : "") } } if (e.data && e.hasContent && e.contentType !== !1 || c.contentType) l["Content-Type"] = e.contentType; e.ifModified && (k = k || e.url, d.lastModified[k] && (l["If-Modified-Since"] = d.lastModified[k]), d.etag[k] && (l["If-None-Match"] = d.etag[k])), l.Accept = e.dataTypes[0] && e.accepts[e.dataTypes[0]] ? e.accepts[e.dataTypes[0]] + (e.dataTypes[0] !== "*" ? ", */*; q=0.01" : "") : e.accepts["*"]; for (t in e.headers) u.setRequestHeader(t, e.headers[t]); if (e.beforeSend && (e.beforeSend.call(f, u, e) === !1 || r === 2)) { u.abort(); return !1 } for (t in { success: 1, error: 1, complete: 1 }) u[t](e[t]); o = bP(bK, e, c, u); if (o) { u.readyState = 1, s && g.trigger("ajaxSend", [u, e]), e.async && e.timeout > 0 && (p = setTimeout(function () { u.abort("timeout") }, e.timeout)); try { r = 1, o.send(l, v) } catch (y) { status < 2 ? v(-1, y) : d.error(y) } } else v(-1, "No Transport"); return u }, param: function (a, c) { var e = [], f = function (a, b) { b = d.isFunction(b) ? b() : b, e[e.length] = encodeURIComponent(a) + "=" + encodeURIComponent(b) }; c === b && (c = d.ajaxSettings.traditional); if (d.isArray(a) || a.jquery && !d.isPlainObject(a)) d.each(a, function () { f(this.name, this.value) }); else for (var g in a) bQ(g, a[g], c, f); return e.join("&").replace(br, "+") } }), d.extend({ active: 0, lastModified: {}, etag: {} }); var bT = d.now(), bU = /(\=)\?(&|$)|\?\?/i; d.ajaxSetup({ jsonp: "callback", jsonpCallback: function () { return d.expando + "_" + bT++ } }), d.ajaxPrefilter("json jsonp", function (b, c, e) { var f = typeof b.data === "string"; if (b.dataTypes[0] === "jsonp" || c.jsonpCallback || c.jsonp != null || b.jsonp !== !1 && (bU.test(b.url) || f && bU.test(b.data))) { var g, h = b.jsonpCallback = d.isFunction(b.jsonpCallback) ? b.jsonpCallback() : b.jsonpCallback, i = a[h], j = b.url, k = b.data, l = "$1" + h + "$2", m = function () { a[h] = i, g && d.isFunction(i) && a[h](g[0]) }; b.jsonp !== !1 && (j = j.replace(bU, l), b.url === j && (f && (k = k.replace(bU, l)), b.data === k && (j += (/\?/.test(j) ? "&" : "?") + b.jsonp + "=" + h))), b.url = j, b.data = k, a[h] = function (a) { g = [a] }, e.then(m, m), b.converters["script json"] = function () { g || d.error(h + " was not called"); return g[0] }, b.dataTypes[0] = "json"; return "script" } }), d.ajaxSetup({ accepts: { script: "text/javascript, application/javascript, application/ecmascript, application/x-ecmascript" }, contents: { script: /javascript|ecmascript/ }, converters: { "text script": function (a) { d.globalEval(a); return a } } }), d.ajaxPrefilter("script", function (a) { a.cache === b && (a.cache = !1), a.crossDomain && (a.type = "GET", a.global = !1) }), d.ajaxTransport("script", function (a) { if (a.crossDomain) { var d, e = c.head || c.getElementsByTagName("head")[0] || c.documentElement; return { send: function (f, g) { d = c.createElement("script"), d.async = "async", a.scriptCharset && (d.charset = a.scriptCharset), d.src = a.url, d.onload = d.onreadystatechange = function (a, c) { if (!d.readyState || /loaded|complete/.test(d.readyState)) d.onload = d.onreadystatechange = null, e && d.parentNode && e.removeChild(d), d = b, c || g(200, "success") }, e.insertBefore(d, e.firstChild) }, abort: function () { d && d.onload(0, 1) } } } }); var bV = d.now(), bW, bX; d.ajaxSettings.xhr = a.ActiveXObject ? function () { return !this.isLocal && bZ() || b$() } : bZ, bX = d.ajaxSettings.xhr(), d.support.ajax = !!bX, d.support.cors = bX && "withCredentials" in bX, bX = b, d.support.ajax && d.ajaxTransport(function (a) { if (!a.crossDomain || d.support.cors) { var c; return { send: function (e, f) { var g = a.xhr(), h, i; a.username ? g.open(a.type, a.url, a.async, a.username, a.password) : g.open(a.type, a.url, a.async); if (a.xhrFields) for (i in a.xhrFields) g[i] = a.xhrFields[i]; a.mimeType && g.overrideMimeType && g.overrideMimeType(a.mimeType), !a.crossDomain && !e["X-Requested-With"] && (e["X-Requested-With"] = "XMLHttpRequest"); try { for (i in e) g.setRequestHeader(i, e[i]) } catch (j) { } g.send(a.hasContent && a.data || null), c = function (e, i) { var j, k, l, m, n; try { if (c && (i || g.readyState === 4)) { c = b, h && (g.onreadystatechange = d.noop, delete bW[h]); if (i) g.readyState !== 4 && g.abort(); else { j = g.status, l = g.getAllResponseHeaders(), m = {}, n = g.responseXML, n && n.documentElement && (m.xml = n), m.text = g.responseText; try { k = g.statusText } catch (o) { k = "" } j || !a.isLocal || a.crossDomain ? j === 1223 && (j = 204) : j = m.text ? 200 : 404 } } } catch (p) { i || f(-1, p) } m && f(j, k, m, l) }, a.async && g.readyState !== 4 ? (bW || (bW = {}, bY()), h = bV++, g.onreadystatechange = bW[h] = c) : c() }, abort: function () { c && c(0, 1) } } } }); var b_ = {}, ca = /^(?:toggle|show|hide)$/, cb = /^([+\-]=)?([\d+.\-]+)([a-z%]*)$/i, cc, cd = [["height", "marginTop", "marginBottom", "paddingTop", "paddingBottom"], ["width", "marginLeft", "marginRight", "paddingLeft", "paddingRight"], ["opacity"]]; d.fn.extend({ show: function (a, b, c) { var e, f; if (a || a === 0) return this.animate(ce("show", 3), a, b, c); for (var g = 0, h = this.length; g < h; g++) e = this[g], f = e.style.display, !d._data(e, "olddisplay") && f === "none" && (f = e.style.display = ""), f === "" && d.css(e, "display") === "none" && d._data(e, "olddisplay", cf(e.nodeName)); for (g = 0; g < h; g++) { e = this[g], f = e.style.display; if (f === "" || f === "none") e.style.display = d._data(e, "olddisplay") || "" } return this }, hide: function (a, b, c) { if (a || a === 0) return this.animate(ce("hide", 3), a, b, c); for (var e = 0, f = this.length; e < f; e++) { var g = d.css(this[e], "display"); g !== "none" && !d._data(this[e], "olddisplay") && d._data(this[e], "olddisplay", g) } for (e = 0; e < f; e++) this[e].style.display = "none"; return this }, _toggle: d.fn.toggle, toggle: function (a, b, c) { var e = typeof a === "boolean"; d.isFunction(a) && d.isFunction(b) ? this._toggle.apply(this, arguments) : a == null || e ? this.each(function () { var b = e ? a : d(this).is(":hidden"); d(this)[b ? "show" : "hide"]() }) : this.animate(ce("toggle", 3), a, b, c); return this }, fadeTo: function (a, b, c, d) { return this.filter(":hidden").css("opacity", 0).show().end().animate({ opacity: b }, a, c, d) }, animate: function (a, b, c, e) { var f = d.speed(b, c, e); if (d.isEmptyObject(a)) return this.each(f.complete); return this[f.queue === !1 ? "each" : "queue"](function () { var b = d.extend({}, f), c, e = this.nodeType === 1, g = e && d(this).is(":hidden"), h = this; for (c in a) { var i = d.camelCase(c); c !== i && (a[i] = a[c], delete a[c], c = i); if (a[c] === "hide" && g || a[c] === "show" && !g) return b.complete.call(this); if (e && (c === "height" || c === "width")) { b.overflow = [this.style.overflow, this.style.overflowX, this.style.overflowY]; if (d.css(this, "display") === "inline" && d.css(this, "float") === "none") if (d.support.inlineBlockNeedsLayout) { var j = cf(this.nodeName); j === "inline" ? this.style.display = "inline-block" : (this.style.display = "inline", this.style.zoom = 1) } else this.style.display = "inline-block" } d.isArray(a[c]) && ((b.specialEasing = b.specialEasing || {})[c] = a[c][1], a[c] = a[c][0]) } b.overflow != null && (this.style.overflow = "hidden"), b.curAnim = d.extend({}, a), d.each(a, function (c, e) { var f = new d.fx(h, b, c); if (ca.test(e)) f[e === "toggle" ? g ? "show" : "hide" : e](a); else { var i = cb.exec(e), j = f.cur(); if (i) { var k = parseFloat(i[2]), l = i[3] || (d.cssNumber[c] ? "" : "px"); l !== "px" && (d.style(h, c, (k || 1) + l), j = (k || 1) / f.cur() * j, d.style(h, c, j + l)), i[1] && (k = (i[1] === "-=" ? -1 : 1) * k + j), f.custom(j, k, l) } else f.custom(j, e, "") } }); return !0 }) }, stop: function (a, b) { var c = d.timers; a && this.queue([]), this.each(function () { for (var a = c.length - 1; a >= 0; a--) c[a].elem === this && (b && c[a](!0), c.splice(a, 1)) }), b || this.dequeue(); return this } }), d.each({ slideDown: ce("show", 1), slideUp: ce("hide", 1), slideToggle: ce("toggle", 1), fadeIn: { opacity: "show" }, fadeOut: { opacity: "hide" }, fadeToggle: { opacity: "toggle" } }, function (a, b) { d.fn[a] = function (a, c, d) { return this.animate(b, a, c, d) } }), d.extend({ speed: function (a, b, c) { var e = a && typeof a === "object" ? d.extend({}, a) : { complete: c || !c && b || d.isFunction(a) && a, duration: a, easing: c && b || b && !d.isFunction(b) && b }; e.duration = d.fx.off ? 0 : typeof e.duration === "number" ? e.duration : e.duration in d.fx.speeds ? d.fx.speeds[e.duration] : d.fx.speeds._default, e.old = e.complete, e.complete = function () { e.queue !== !1 && d(this).dequeue(), d.isFunction(e.old) && e.old.call(this) }; return e }, easing: { linear: function (a, b, c, d) { return c + d * a }, swing: function (a, b, c, d) { return (-Math.cos(a * Math.PI) / 2 + .5) * d + c } }, timers: [], fx: function (a, b, c) { this.options = b, this.elem = a, this.prop = c, b.orig || (b.orig = {}) } }), d.fx.prototype = { update: function () { this.options.step && this.options.step.call(this.elem, this.now, this), (d.fx.step[this.prop] || d.fx.step._default)(this) }, cur: function () { if (this.elem[this.prop] != null && (!this.elem.style || this.elem.style[this.prop] == null)) return this.elem[this.prop]; var a, b = d.css(this.elem, this.prop); return isNaN(a = parseFloat(b)) ? !b || b === "auto" ? 0 : b : a }, custom: function (a, b, c) { function g(a) { return e.step(a) } var e = this, f = d.fx; this.startTime = d.now(), this.start = a, this.end = b, this.unit = c || this.unit || (d.cssNumber[this.prop] ? "" : "px"), this.now = this.start, this.pos = this.state = 0, g.elem = this.elem, g() && d.timers.push(g) && !cc && (cc = setInterval(f.tick, f.interval)) }, show: function () { this.options.orig[this.prop] = d.style(this.elem, this.prop), this.options.show = !0, this.custom(this.prop === "width" || this.prop === "height" ? 1 : 0, this.cur()), d(this.elem).show() }, hide: function () { this.options.orig[this.prop] = d.style(this.elem, this.prop), this.options.hide = !0, this.custom(this.cur(), 0) }, step: function (a) { var b = d.now(), c = !0; if (a || b >= this.options.duration + this.startTime) { this.now = this.end, this.pos = this.state = 1, this.update(), this.options.curAnim[this.prop] = !0; for (var e in this.options.curAnim) this.options.curAnim[e] !== !0 && (c = !1); if (c) { if (this.options.overflow != null && !d.support.shrinkWrapBlocks) { var f = this.elem, g = this.options; d.each(["", "X", "Y"], function (a, b) { f.style["overflow" + b] = g.overflow[a] }) } this.options.hide && d(this.elem).hide(); if (this.options.hide || this.options.show) for (var h in this.options.curAnim) d.style(this.elem, h, this.options.orig[h]); this.options.complete.call(this.elem) } return !1 } var i = b - this.startTime; this.state = i / this.options.duration; var j = this.options.specialEasing && this.options.specialEasing[this.prop], k = this.options.easing || (d.easing.swing ? "swing" : "linear"); this.pos = d.easing[j || k](this.state, i, 0, 1, this.options.duration), this.now = this.start + (this.end - this.start) * this.pos, this.update(); return !0 } }, d.extend(d.fx, { tick: function () { var a = d.timers; for (var b = 0; b < a.length; b++) a[b]() || a.splice(b--, 1); a.length || d.fx.stop() }, interval: 13, stop: function () { clearInterval(cc), cc = null }, speeds: { slow: 600, fast: 200, _default: 400 }, step: { opacity: function (a) { d.style(a.elem, "opacity", a.now) }, _default: function (a) { a.elem.style && a.elem.style[a.prop] != null ? a.elem.style[a.prop] = (a.prop === "width" || a.prop === "height" ? Math.max(0, a.now) : a.now) + a.unit : a.elem[a.prop] = a.now } } }), d.expr && d.expr.filters && (d.expr.filters.animated = function (a) { return d.grep(d.timers, function (b) { return a === b.elem }).length }); var cg = /^t(?:able|d|h)$/i, ch = /^(?:body|html)$/i; "getBoundingClientRect" in c.documentElement ? d.fn.offset = function (a) { var b = this[0], c; if (a) return this.each(function (b) { d.offset.setOffset(this, a, b) }); if (!b || !b.ownerDocument) return null; if (b === b.ownerDocument.body) return d.offset.bodyOffset(b); try { c = b.getBoundingClientRect() } catch (e) { } var f = b.ownerDocument, g = f.documentElement; if (!c || !d.contains(g, b)) return c ? { top: c.top, left: c.left } : { top: 0, left: 0 }; var h = f.body, i = ci(f), j = g.clientTop || h.clientTop || 0, k = g.clientLeft || h.clientLeft || 0, l = i.pageYOffset || d.support.boxModel && g.scrollTop || h.scrollTop, m = i.pageXOffset || d.support.boxModel && g.scrollLeft || h.scrollLeft, n = c.top + l - j, o = c.left + m - k; return { top: n, left: o } } : d.fn.offset = function (a) { var b = this[0]; if (a) return this.each(function (b) { d.offset.setOffset(this, a, b) }); if (!b || !b.ownerDocument) return null; if (b === b.ownerDocument.body) return d.offset.bodyOffset(b); d.offset.initialize(); var c, e = b.offsetParent, f = b, g = b.ownerDocument, h = g.documentElement, i = g.body, j = g.defaultView, k = j ? j.getComputedStyle(b, null) : b.currentStyle, l = b.offsetTop, m = b.offsetLeft; while ((b = b.parentNode) && b !== i && b !== h) { if (d.offset.supportsFixedPosition && k.position === "fixed") break; c = j ? j.getComputedStyle(b, null) : b.currentStyle, l -= b.scrollTop, m -= b.scrollLeft, b === e && (l += b.offsetTop, m += b.offsetLeft, d.offset.doesNotAddBorder && (!d.offset.doesAddBorderForTableAndCells || !cg.test(b.nodeName)) && (l += parseFloat(c.borderTopWidth) || 0, m += parseFloat(c.borderLeftWidth) || 0), f = e, e = b.offsetParent), d.offset.subtractsBorderForOverflowNotVisible && c.overflow !== "visible" && (l += parseFloat(c.borderTopWidth) || 0, m += parseFloat(c.borderLeftWidth) || 0), k = c } if (k.position === "relative" || k.position === "static") l += i.offsetTop, m += i.offsetLeft; d.offset.supportsFixedPosition && k.position === "fixed" && (l += Math.max(h.scrollTop, i.scrollTop), m += Math.max(h.scrollLeft, i.scrollLeft)); return { top: l, left: m } }, d.offset = { initialize: function () { var a = c.body, b = c.createElement("div"), e, f, g, h, i = parseFloat(d.css(a, "marginTop")) || 0, j = "<div style='position:absolute;top:0;left:0;margin:0;border:5px solid #000;padding:0;width:1px;height:1px;'><div></div></div><table style='position:absolute;top:0;left:0;margin:0;border:5px solid #000;padding:0;width:1px;height:1px;' cellpadding='0' cellspacing='0'><tr><td></td></tr></table>"; d.extend(b.style, { position: "absolute", top: 0, left: 0, margin: 0, border: 0, width: "1px", height: "1px", visibility: "hidden" }), b.innerHTML = j, a.insertBefore(b, a.firstChild), e = b.firstChild, f = e.firstChild, h = e.nextSibling.firstChild.firstChild, this.doesNotAddBorder = f.offsetTop !== 5, this.doesAddBorderForTableAndCells = h.offsetTop === 5, f.style.position = "fixed", f.style.top = "20px", this.supportsFixedPosition = f.offsetTop === 20 || f.offsetTop === 15, f.style.position = f.style.top = "", e.style.overflow = "hidden", e.style.position = "relative", this.subtractsBorderForOverflowNotVisible = f.offsetTop === -5, this.doesNotIncludeMarginInBodyOffset = a.offsetTop !== i, a.removeChild(b), d.offset.initialize = d.noop }, bodyOffset: function (a) { var b = a.offsetTop, c = a.offsetLeft; d.offset.initialize(), d.offset.doesNotIncludeMarginInBodyOffset && (b += parseFloat(d.css(a, "marginTop")) || 0, c += parseFloat(d.css(a, "marginLeft")) || 0); return { top: b, left: c } }, setOffset: function (a, b, c) { var e = d.css(a, "position"); e === "static" && (a.style.position = "relative"); var f = d(a), g = f.offset(), h = d.css(a, "top"), i = d.css(a, "left"), j = (e === "absolute" || e === "fixed") && d.inArray("auto", [h, i]) > -1, k = {}, l = {}, m, n; j && (l = f.position()), m = j ? l.top : parseInt(h, 10) || 0, n = j ? l.left : parseInt(i, 10) || 0, d.isFunction(b) && (b = b.call(a, c, g)), b.top != null && (k.top = b.top - g.top + m), b.left != null && (k.left = b.left - g.left + n), "using" in b ? b.using.call(a, k) : f.css(k) } }, d.fn.extend({ position: function () { if (!this[0]) return null; var a = this[0], b = this.offsetParent(), c = this.offset(), e = ch.test(b[0].nodeName) ? { top: 0, left: 0 } : b.offset(); c.top -= parseFloat(d.css(a, "marginTop")) || 0, c.left -= parseFloat(d.css(a, "marginLeft")) || 0, e.top += parseFloat(d.css(b[0], "borderTopWidth")) || 0, e.left += parseFloat(d.css(b[0], "borderLeftWidth")) || 0; return { top: c.top - e.top, left: c.left - e.left } }, offsetParent: function () { return this.map(function () { var a = this.offsetParent || c.body; while (a && (!ch.test(a.nodeName) && d.css(a, "position") === "static")) a = a.offsetParent; return a }) } }), d.each(["Left", "Top"], function (a, c) { var e = "scroll" + c; d.fn[e] = function (c) { var f = this[0], g; if (!f) return null; if (c !== b) return this.each(function () { g = ci(this), g ? g.scrollTo(a ? d(g).scrollLeft() : c, a ? c : d(g).scrollTop()) : this[e] = c }); g = ci(f); return g ? "pageXOffset" in g ? g[a ? "pageYOffset" : "pageXOffset"] : d.support.boxModel && g.document.documentElement[e] || g.document.body[e] : f[e] } }), d.each(["Height", "Width"], function (a, c) { var e = c.toLowerCase(); d.fn["inner" + c] = function () { return this[0] ? parseFloat(d.css(this[0], e, "padding")) : null }, d.fn["outer" + c] = function (a) { return this[0] ? parseFloat(d.css(this[0], e, a ? "margin" : "border")) : null }, d.fn[e] = function (a) { var f = this[0]; if (!f) return a == null ? null : this; if (d.isFunction(a)) return this.each(function (b) { var c = d(this); c[e](a.call(this, b, c[e]())) }); if (d.isWindow(f)) { var g = f.document.documentElement["client" + c]; return f.document.compatMode === "CSS1Compat" && g || f.document.body["client" + c] || g } if (f.nodeType === 9) return Math.max(f.documentElement["client" + c], f.body["scroll" + c], f.documentElement["scroll" + c], f.body["offset" + c], f.documentElement["offset" + c]); if (a === b) { var h = d.css(f, e), i = parseFloat(h); return d.isNaN(i) ? h : i } return this.css(e, typeof a === "string" ? a : a + "px") } }), a.jQuery = a.$ = d })(window);
              /* jQuery Floating Scrollbar - v0.4 - 02/28/2011 */
              (function ($) { var win = $(this), html = $('html'), elems = $([]), current, previous, scroller = $('<div id="floating-scrollbar"><div/></div>'), scrollerInner = scroller.children(); scroller.hide().css({ position: 'fixed', bottom: 0, height: '30px', overflowX: 'auto', overflowY: 'hidden' }).scroll(function () { current && current.scrollLeft(scroller.scrollLeft()) }); scrollerInner.css({ border: '1px solid #fff', opacity: 0.01 }); $.fn.floatingScrollbar = function (state) { if (state === false) { elems = elems.not(this); this.unbind('scroll', scrollCurrent); if (!elems.length) { scroller.detach(); win.unbind('resize scroll', update) } } else if (this.length) { if (!elems.length) { win.resize(update).scroll(update) } elems = elems.add(this) } update(); return this }; $.floatingScrollbarUpdate = update; function setState(state) { scroller.toggle(!!state) } function scrollCurrent() { current && scroller.scrollLeft(current.scrollLeft()) } function update() { previous = current; current = null; elems.each(function () { var elem = $(this), top = elem.offset().top, bottom = top + elem.height(), viewportBottom = win.scrollTop() + win.height(), topOffset = 30; if (top + topOffset < viewportBottom && bottom > viewportBottom) { current = elem; return false } }); if (!current) { setState(); return } var scroll = current.scrollLeft(), scrollMax = current.scrollLeft(90019001).scrollLeft(), widthOuter = current.innerWidth(), widthInner = widthOuter + scrollMax; current.scrollLeft(scroll); if (widthInner <= widthOuter) { setState(); return } setState(true); if (!previous || previous[0] !== current[0]) { previous && previous.unbind('scroll', scrollCurrent); current.scroll(scrollCurrent).after(scroller) } scroller.css({ left: current.offset().left - win.scrollLeft(), width: widthOuter }).scrollLeft(scroll); scrollerInner.width(widthInner) } })(jQuery); $(function () { $('.sh .highlight, .sample').floatingScrollbar() })
              /* Epikriis */
              function show_print_options() { if (document.getElementById("print_select").className == "hide_in_print") { document.getElementById("print_select").className = "hide_in_print hidden" } else { document.getElementById("print_select").className = "hide_in_print" } } function printMenuItemSelect(e) { if (e.hasClass("print_menu_item_all")) { $("body").find(".print_menu_item:not(.print_menu_item_all)").each(function () { $(this).removeAttr("checked") }) } else { $("body").find(".print_menu_item.print_menu_item_all").removeAttr("checked") } } function printpage() { if ($("body").find(".print_menu_item.print_menu_item_all").is(":checked")) { $("body").find("[id=div_osakondadesviibimine]").removeClass("hide_in_print").removeClass("hidden").addClass("div_show_only_in_print"); $("body").find("[id=tableSurm], [id=vastutaja]").removeClass("hide_in_print"); $("body").find(".tdTableBlock").filter(function () { return $(this).hasClass("selectable") }).removeClass("hide_in_print"); $("body").find("[id=label_print_all], [id=seisundi_kirjeldus]").removeClass("hidden").removeClass("hide_in_print").addClass("div_show_only_in_print"); $("body").find("[id=label_print_part]").removeClass("div_show_only_in_print").addClass("hidden").addClass("hide_in_print") } else { $("body").find(".tdTableBlock").filter(function () { return $(this).hasClass("selectable") }).addClass("hide_in_print"); $("body").find("[id=div_osakondadesviibimine]").removeClass("div_show_only_in_print").addClass("hide_in_print").addClass("hidden"); $("body").find("[id=tableSurm], [id=vastutaja]").addClass("hide_in_print"); $("body").find(".print_menu_item:not(.print_menu_item_all):checked").each(function () { $("body").find(".tdTableBlock.selectable." + $(this).attr("block")).removeClass("hide_in_print") }); $("body").find("[id=label_print_all], [id=seisundi_kirjeldus]").removeClass("div_show_only_in_print").addClass("hidden").addClass("hide_in_print"); $("body").find("[id=label_print_part]").removeClass("hidden").removeClass("hide_in_print").addClass("div_show_only_in_print") } window.print() } function show_all_hidden_data() { $("[id$=-list-link]").click(); $("[id=show-ref-link]").click(); $(".div_show_only_in_print").css("display", "block"); $(".show_text_in_print").css("display", "inline"); $(".show_table_row_in_print").css("display", "table-row"); $(".show_cell_only_in_print").css("display", "table-cell"); var e = $("#show-all-hidden-link b"); e.text(e.attr("status_text").split(";")[1]); $("#show-all-hidden-link").attr("href", "javascript:hide_all_hidden_data()") } function hide_all_hidden_data() { $("[id$=-list-link]").click(); $("[id=show-ref-link]").click(); $(".div_show_only_in_print").css("display", "none"); $(".show_text_in_print").css("display", "none"); $(".show_table_row_in_print").css("display", "none"); $(".show_cell_only_in_print").css("display", "none"); var e = $("#show-all-hidden-link b"); e.text(e.attr("status_text").split(";")[0]); $("#show-all-hidden-link").attr("href", "javascript:show_all_hidden_data()") } (function (e, t) { function n(e) { return A.isWindow(e) ? e : e.nodeType === 9 ? e.defaultView || e.parentWindow : !1 } function r(e) { if (!nn[e]) { var t = A("<" + e + ">").appendTo("body"), n = t.css("display"); t.remove(); if (n === "none" || n === "") n = "block"; nn[e] = n } return nn[e] } function i(e, t) { var n = {}; A.each(un.concat.apply([], un.slice(0, t)), function () { n[this] = e }); return n } function s() { try { return new e.ActiveXObject("Microsoft.XMLHTTP") } catch (t) { } } function o() { try { return new e.XMLHttpRequest } catch (t) { } } function u() { A(e).unload(function () { for (var e in en) en[e](0, 1) }) } function a(e, n) { e.dataFilter && (n = e.dataFilter(n, e.dataType)); var r = e.dataTypes, i = {}, s, o, u = r.length, a, f = r[0], l, c, h, p, d; for (s = 1; s < u; s++) { if (s === 1) for (o in e.converters) typeof o === "string" && (i[o.toLowerCase()] = e.converters[o]); l = f, f = r[s]; if (f === "*") f = l; else if (l !== "*" && l !== f) { c = l + " " + f, h = i[c] || i["* " + f]; if (!h) { d = t; for (p in i) { a = p.split(" "); if (a[0] === l || a[0] === "*") { d = i[a[1] + " " + f]; if (d) { p = i[p], p === !0 ? h = d : d === !0 && (h = p); break } } } } !h && !d && A.error("No conversion from " + c.replace(" ", " to ")), h !== !0 && (n = h ? h(n) : d(p(n))) } } return n } function f(e, n, r) { var i = e.contents, s = e.dataTypes, o = e.responseFields, u, a, f, l; for (a in o) a in r && (n[o[a]] = r[a]); while (s[0] === "*") s.shift(), u === t && (u = e.mimeType || n.getResponseHeader("content-type")); if (u) for (a in i) if (i[a] && i[a].test(u)) { s.unshift(a); break } if (s[0] in r) f = s[0]; else { for (a in r) { if (!s[0] || e.converters[a + " " + s[0]]) { f = a; break } l || (l = a) } f = f || l } if (f) { f !== s[0] && s.unshift(f); return r[f] } } function l(e, t, n, r) { if (A.isArray(t) && t.length) A.each(t, function (t, i) { n || At.test(e) ? r(e, i) : l(e + "[" + (typeof i === "object" || A.isArray(i) ? t : "") + "]", i, n, r) }); else if (n || t == null || typeof t !== "object") r(e, t); else if (A.isArray(t) || A.isEmptyObject(t)) r(e, ""); else for (var i in t) l(e + "[" + i + "]", t[i], n, r) } function c(e, n, r, i, s, o) { s = s || n.dataTypes[0], o = o || {}, o[s] = !0; var u = e[s], a = 0, f = u ? u.length : 0, l = e === Vt, h; for (; a < f && (l || !h) ; a++) h = u[a](n, r, i), typeof h === "string" && (!l || o[h] ? h = t : (n.dataTypes.unshift(h), h = c(e, n, r, i, h, o))); (l || !h) && !o["*"] && (h = c(e, n, r, i, "*", o)); return h } function h(e) { return function (t, n) { typeof t !== "string" && (n = t, t = "*"); if (A.isFunction(n)) { var r = t.toLowerCase().split(qt), i = 0, s = r.length, o, u, a; for (; i < s; i++) o = r[i], a = /^\+/.test(o), a && (o = o.substr(1) || "*"), u = e[o] = e[o] || [], u[a ? "unshift" : "push"](n) } } } function p(e, t, n) { var r = t === "width" ? St : xt, i = t === "width" ? e.offsetWidth : e.offsetHeight; if (n === "border") return i; A.each(r, function () { n || (i -= parseFloat(A.css(e, "padding" + this)) || 0), n === "margin" ? i += parseFloat(A.css(e, "margin" + this)) || 0 : i -= parseFloat(A.css(e, "border" + this + "Width")) || 0 }); return i } function d(e, t) { t.src ? A.ajax({ url: t.src, async: !1, dataType: "script" }) : A.globalEval(t.text || t.textContent || t.innerHTML || ""), t.parentNode && t.parentNode.removeChild(t) } function v(e) { return "getElementsByTagName" in e ? e.getElementsByTagName("*") : "querySelectorAll" in e ? e.querySelectorAll("*") : [] } function m(e, t) { if (t.nodeType === 1) { var n = t.nodeName.toLowerCase(); t.clearAttributes(), t.mergeAttributes(e); if (n === "object") t.outerHTML = e.outerHTML; else if (n !== "input" || e.type !== "checkbox" && e.type !== "radio") { if (n === "option") t.selected = e.defaultSelected; else if (n === "input" || n === "textarea") t.defaultValue = e.defaultValue } else e.checked && (t.defaultChecked = t.checked = e.checked), t.value !== e.value && (t.value = e.value); t.removeAttribute(A.expando) } } function g(e, t) { if (t.nodeType === 1 && A.hasData(e)) { var n = A.expando, r = A.data(e), i = A.data(t, r); if (r = r[n]) { var s = r.events; i = i[n] = A.extend({}, r); if (s) { delete i.handle, i.events = {}; for (var o in s) for (var u = 0, a = s[o].length; u < a; u++) A.event.add(t, o + (s[o][u].namespace ? "." : "") + s[o][u].namespace, s[o][u], s[o][u].data) } } } } function y(e, t) { return A.nodeName(e, "table") ? e.getElementsByTagName("tbody")[0] || e.appendChild(e.ownerDocument.createElement("tbody")) : e } function b(e, t, n) { if (A.isFunction(t)) return A.grep(e, function (e, r) { var i = !!t.call(e, r, e); return i === n }); if (t.nodeType) return A.grep(e, function (e, r) { return e === t === n }); if (typeof t === "string") { var r = A.grep(e, function (e) { return e.nodeType === 1 }); if (nt.test(t)) return A.filter(t, r, !n); t = A.filter(t, r) } return A.grep(e, function (e, r) { return A.inArray(e, t) >= 0 === n }) } function w(e) { return !e || !e.parentNode || e.parentNode.nodeType === 11 } function E(e, t) { return (e && e !== "*" ? e + "." : "") + t.replace(z, "`").replace(W, "&") } function S(e) { var t, n, r, i, s, o, u, a, f, l, c, h, p, d = [], v = [], m = A._data(this, "events"); if (e.liveFired !== this && m && m.live && !e.target.disabled && (!e.button || e.type !== "click")) { e.namespace && (h = new RegExp("(^|\\.)" + e.namespace.split(".").join("\\.(?:.*\\.)?") + "(\\.|$)")), e.liveFired = this; var g = m.live.slice(0); for (u = 0; u < g.length; u++) s = g[u], s.origType.replace(R, "") === e.type ? v.push(s.selector) : g.splice(u--, 1); i = A(e.target).closest(v, e.currentTarget); for (a = 0, f = i.length; a < f; a++) { c = i[a]; for (u = 0; u < g.length; u++) { s = g[u]; if (c.selector === s.selector && (!h || h.test(s.namespace)) && !c.elem.disabled) { o = c.elem, r = null; if (s.preType === "mouseenter" || s.preType === "mouseleave") e.type = s.preType, r = A(e.relatedTarget).closest(s.selector)[0]; (!r || r !== o) && d.push({ elem: o, handleObj: s, level: c.level }) } } } for (a = 0, f = d.length; a < f; a++) { i = d[a]; if (n && i.level > n) break; e.currentTarget = i.elem, e.data = i.handleObj.data, e.handleObj = i.handleObj, p = i.handleObj.origHandler.apply(i.elem, arguments); if (p === !1 || e.isPropagationStopped()) { n = i.level, p === !1 && (t = !1); if (e.isImmediatePropagationStopped()) break } } return t } } function x(e, n, r) { var i = A.extend({}, r[0]); i.type = e, i.originalEvent = {}, i.liveFired = t, A.event.handle.call(n, i), i.isDefaultPrevented() && r[0].preventDefault() } function T() { return !0 } function N() { return !1 } function C(e) { for (var t in e) if (t !== "toJSON") return !1; return !0 } function k(e, n, r) { if (r === t && e.nodeType === 1) { r = e.getAttribute("data-" + n); if (typeof r === "string") { try { r = r === "true" ? !0 : r === "false" ? !1 : r === "null" ? null : A.isNaN(r) ? _.test(r) ? A.parseJSON(r) : r : parseFloat(r) } catch (i) { } A.data(e, n, r) } else r = t } return r } var L = e.document, A = function () { function n() { if (!r.isReady) { try { L.documentElement.doScroll("left") } catch (e) { setTimeout(n, 1); return } r.ready() } } var r = function (e, t) { return new r.fn.init(e, t, o) }, i = e.jQuery, s = e.$, o, u = /^(?:[^<]*(<[\w\W]+>)[^>]*$|#([\w\-]+)$)/, a = /\S/, f = /^\s+/, l = /\s+$/, c = /\d/, h = /^<(\w+)\s*\/?>(?:<\/\1>)?$/, p = /^[\],:{}\s]*$/, d = /\\(?:["\\\/bfnrt]|u[0-9a-fA-F]{4})/g, v = /"[^"\\\n\r]*"|true|false|null|-?\d+(?:\.\d*)?(?:[eE][+\-]?\d+)?/g, m = /(?:^|:|,)(?:\s*\[)+/g, g = /(webkit)[ \/]([\w.]+)/, y = /(opera)(?:.*version)?[ \/]([\w.]+)/, b = /(msie) ([\w.]+)/, w = /(mozilla)(?:.*? rv:([\w.]+))?/, E = navigator.userAgent, S, x, T, N = Object.prototype.toString, C = Object.prototype.hasOwnProperty, k = Array.prototype.push, A = Array.prototype.slice, O = String.prototype.trim, M = Array.prototype.indexOf, _ = {}; r.fn = r.prototype = { constructor: r, init: function (e, n, i) { var s, o, a, f; if (!e) return this; if (e.nodeType) { this.context = this[0] = e, this.length = 1; return this } if (e === "body" && !n && L.body) { this.context = L, this[0] = L.body, this.selector = "body", this.length = 1; return this } if (typeof e === "string") { s = u.exec(e); if (!s || !s[1] && n) return !n || n.jquery ? (n || i).find(e) : this.constructor(n).find(e); if (s[1]) { n = n instanceof r ? n[0] : n, f = n ? n.ownerDocument || n : L, a = h.exec(e), a ? r.isPlainObject(n) ? (e = [L.createElement(a[1])], r.fn.attr.call(e, n, !0)) : e = [f.createElement(a[1])] : (a = r.buildFragment([s[1]], [f]), e = (a.cacheable ? r.clone(a.fragment) : a.fragment).childNodes); return r.merge(this, e) } o = L.getElementById(s[2]); if (o && o.parentNode) { if (o.id !== s[2]) return i.find(e); this.length = 1, this[0] = o } this.context = L, this.selector = e; return this } if (r.isFunction(e)) return i.ready(e); e.selector !== t && (this.selector = e.selector, this.context = e.context); return r.makeArray(e, this) }, selector: "", jquery: "1.5.2", length: 0, size: function () { return this.length }, toArray: function () { return A.call(this, 0) }, get: function (e) { return e == null ? this.toArray() : e < 0 ? this[this.length + e] : this[e] }, pushStack: function (e, t, n) { var i = this.constructor(); r.isArray(e) ? k.apply(i, e) : r.merge(i, e), i.prevObject = this, i.context = this.context, t === "find" ? i.selector = this.selector + (this.selector ? " " : "") + n : t && (i.selector = this.selector + "." + t + "(" + n + ")"); return i }, each: function (e, t) { return r.each(this, e, t) }, ready: function (e) { r.bindReady(), x.done(e); return this }, eq: function (e) { return e === -1 ? this.slice(e) : this.slice(e, +e + 1) }, first: function () { return this.eq(0) }, last: function () { return this.eq(-1) }, slice: function () { return this.pushStack(A.apply(this, arguments), "slice", A.call(arguments).join(",")) }, map: function (e) { return this.pushStack(r.map(this, function (t, n) { return e.call(t, n, t) })) }, end: function () { return this.prevObject || this.constructor(null) }, push: k, sort: [].sort, splice: [].splice }, r.fn.init.prototype = r.fn, r.extend = r.fn.extend = function () { var e, n, i, s, o, u, a = arguments[0] || {}, f = 1, l = arguments.length, c = !1; typeof a === "boolean" && (c = a, a = arguments[1] || {}, f = 2), typeof a !== "object" && !r.isFunction(a) && (a = {}), l === f && (a = this, --f); for (; f < l; f++) if ((e = arguments[f]) != null) for (n in e) { i = a[n], s = e[n]; if (a === s) continue; c && s && (r.isPlainObject(s) || (o = r.isArray(s))) ? (o ? (o = !1, u = i && r.isArray(i) ? i : []) : u = i && r.isPlainObject(i) ? i : {}, a[n] = r.extend(c, u, s)) : s !== t && (a[n] = s) } return a }, r.extend({ noConflict: function (t) { e.$ = s, t && (e.jQuery = i); return r }, isReady: !1, readyWait: 1, ready: function (e) { e === !0 && r.readyWait--; if (!r.readyWait || e !== !0 && !r.isReady) { if (!L.body) return setTimeout(r.ready, 1); r.isReady = !0; if (e !== !0 && --r.readyWait > 0) return; x.resolveWith(L, [r]), r.fn.trigger && r(L).trigger("ready").unbind("ready") } }, bindReady: function () { if (!x) { x = r._Deferred(); if (L.readyState === "complete") return setTimeout(r.ready, 1); if (L.addEventListener) L.addEventListener("DOMContentLoaded", T, !1), e.addEventListener("load", r.ready, !1); else if (L.attachEvent) { L.attachEvent("onreadystatechange", T), e.attachEvent("onload", r.ready); var t = !1; try { t = e.frameElement == null } catch (i) { } L.documentElement.doScroll && t && n() } } }, isFunction: function (e) { return r.type(e) === "function" }, isArray: Array.isArray || function (e) { return r.type(e) === "array" }, isWindow: function (e) { return e && typeof e === "object" && "setInterval" in e }, isNaN: function (e) { return e == null || !c.test(e) || isNaN(e) }, type: function (e) { return e == null ? String(e) : _[N.call(e)] || "object" }, isPlainObject: function (e) { if (!e || r.type(e) !== "object" || e.nodeType || r.isWindow(e)) return !1; if (e.constructor && !C.call(e, "constructor") && !C.call(e.constructor.prototype, "isPrototypeOf")) return !1; var n; for (n in e) { } return n === t || C.call(e, n) }, isEmptyObject: function (e) { for (var t in e) return !1; return !0 }, error: function (e) { throw e }, parseJSON: function (t) { if (typeof t !== "string" || !t) return null; t = r.trim(t); if (p.test(t.replace(d, "@").replace(v, "]").replace(m, ""))) return e.JSON && e.JSON.parse ? e.JSON.parse(t) : (new Function("return " + t))(); r.error("Invalid JSON: " + t) }, parseXML: function (t, n, i) { e.DOMParser ? (i = new DOMParser, n = i.parseFromString(t, "text/xml")) : (n = new ActiveXObject("Microsoft.XMLDOM"), n.async = "false", n.loadXML(t)), i = n.documentElement, (!i || !i.nodeName || i.nodeName === "parsererror") && r.error("Invalid XML: " + t); return n }, noop: function () { }, globalEval: function (e) { if (e && a.test(e)) { var t = L.head || L.getElementsByTagName("head")[0] || L.documentElement, n = L.createElement("script"); r.support.scriptEval() ? n.appendChild(L.createTextNode(e)) : n.text = e, t.insertBefore(n, t.firstChild), t.removeChild(n) } }, nodeName: function (e, t) { return e.nodeName && e.nodeName.toUpperCase() === t.toUpperCase() }, each: function (e, n, i) { var s, o = 0, u = e.length, a = u === t || r.isFunction(e); if (i) { if (a) { for (s in e) if (n.apply(e[s], i) === !1) break } else for (; o < u;) if (n.apply(e[o++], i) === !1) break } else if (a) { for (s in e) if (n.call(e[s], s, e[s]) === !1) break } else for (var f = e[0]; o < u && n.call(f, o, f) !== !1; f = e[++o]) { } return e }, trim: O ? function (e) { return e == null ? "" : O.call(e) } : function (e) { return e == null ? "" : (e + "").replace(f, "").replace(l, "") }, makeArray: function (e, t) { var n = t || []; if (e != null) { var i = r.type(e); e.length == null || i === "string" || i === "function" || i === "regexp" || r.isWindow(e) ? k.call(n, e) : r.merge(n, e) } return n }, inArray: function (e, t) { if (t.indexOf) return t.indexOf(e); for (var n = 0, r = t.length; n < r; n++) if (t[n] === e) return n; return -1 }, merge: function (e, n) { var r = e.length, i = 0; if (typeof n.length === "number") for (var s = n.length; i < s; i++) e[r++] = n[i]; else while (n[i] !== t) e[r++] = n[i++]; e.length = r; return e }, grep: function (e, t, n) { var r = [], i; n = !!n; for (var s = 0, o = e.length; s < o; s++) i = !!t(e[s], s), n !== i && r.push(e[s]); return r }, map: function (e, t, n) { var r = [], i; for (var s = 0, o = e.length; s < o; s++) i = t(e[s], s, n), i != null && (r[r.length] = i); return r.concat.apply([], r) }, guid: 1, proxy: function (e, n, i) { arguments.length === 2 && (typeof n === "string" ? (i = e, e = i[n], n = t) : n && !r.isFunction(n) && (i = n, n = t)), !n && e && (n = function () { return e.apply(i || this, arguments) }), e && (n.guid = e.guid = e.guid || n.guid || r.guid++); return n }, access: function (e, n, i, s, o, u) { var a = e.length; if (typeof n === "object") { for (var f in n) r.access(e, f, n[f], s, o, i); return e } if (i !== t) { s = !u && s && r.isFunction(i); for (var l = 0; l < a; l++) o(e[l], n, s ? i.call(e[l], l, o(e[l], n)) : i, u); return e } return a ? o(e[0], n) : t }, now: function () { return (new Date).getTime() }, uaMatch: function (e) { e = e.toLowerCase(); var t = g.exec(e) || y.exec(e) || b.exec(e) || e.indexOf("compatible") < 0 && w.exec(e) || []; return { browser: t[1] || "", version: t[2] || "0" } }, sub: function () { function e(t, n) { return new e.fn.init(t, n) } r.extend(!0, e, this), e.superclass = this, e.fn = e.prototype = this(), e.fn.constructor = e, e.subclass = this.subclass, e.fn.init = function n(n, i) { i && i instanceof r && !(i instanceof e) && (i = e(i)); return r.fn.init.call(this, n, i, t) }, e.fn.init.prototype = e.fn; var t = e(L); return e }, browser: {} }), r.each("Boolean Number String Function Array Date RegExp Object".split(" "), function (e, t) { _["[object " + t + "]"] = t.toLowerCase() }), S = r.uaMatch(E), S.browser && (r.browser[S.browser] = !0, r.browser.version = S.version), r.browser.webkit && (r.browser.safari = !0), M && (r.inArray = function (e, t) { return M.call(t, e) }), a.test(" ") && (f = /^[\s\xA0]+/, l = /[\s\xA0]+$/), o = r(L), L.addEventListener ? T = function () { L.removeEventListener("DOMContentLoaded", T, !1), r.ready() } : L.attachEvent && (T = function () { L.readyState === "complete" && (L.detachEvent("onreadystatechange", T), r.ready()) }); return r }(), O = "then done fail isResolved isRejected promise".split(" "), M = [].slice; A.extend({ _Deferred: function () { var e = [], t, n, r, i = { done: function () { if (!r) { var n = arguments, s, o, u, a, f; t && (f = t, t = 0); for (s = 0, o = n.length; s < o; s++) u = n[s], a = A.type(u), a === "array" ? i.done.apply(i, u) : a === "function" && e.push(u); f && i.resolveWith(f[0], f[1]) } return this }, resolveWith: function (i, s) { if (!r && !t && !n) { s = s || [], n = 1; try { while (e[0]) e.shift().apply(i, s) } finally { t = [i, s], n = 0 } } return this }, resolve: function () { i.resolveWith(this, arguments); return this }, isResolved: function () { return n || t }, cancel: function () { r = 1, e = []; return this } }; return i }, Deferred: function (e) { var t = A._Deferred(), n = A._Deferred(), r; A.extend(t, { then: function (e, n) { t.done(e).fail(n); return this }, fail: n.done, rejectWith: n.resolveWith, reject: n.resolve, isRejected: n.isResolved, promise: function (e) { if (e == null) { if (r) return r; r = e = {} } var n = O.length; while (n--) e[O[n]] = t[O[n]]; return e } }), t.done(n.cancel).fail(t.cancel), delete t.cancel, e && e.call(t, t); return t }, when: function (e) { function t(e) { return function (t) { n[e] = arguments.length > 1 ? M.call(arguments, 0) : t, --s || o.resolveWith(o, M.call(n, 0)) } } var n = arguments, r = 0, i = n.length, s = i, o = i <= 1 && e && A.isFunction(e.promise) ? e : A.Deferred(); if (i > 1) { for (; r < i; r++) n[r] && A.isFunction(n[r].promise) ? n[r].promise().then(t(r), o.reject) : --s; s || o.resolveWith(o, n) } else o !== e && o.resolveWith(o, i ? [e] : []); return o.promise() } }), function () { A.support = {}; var t = L.createElement("div"); t.style.display = "none", t.innerHTML = "   <link/><table></table><a href='/a' style='color:red;float:left;opacity:.55;'>a</a><input type='checkbox'/>"; var n = t.getElementsByTagName("*"), r = t.getElementsByTagName("a")[0], i = L.createElement("select"), s = i.appendChild(L.createElement("option")), o = t.getElementsByTagName("input")[0]; if (n && n.length && r) { A.support = { leadingWhitespace: t.firstChild.nodeType === 3, tbody: !t.getElementsByTagName("tbody").length, htmlSerialize: !!t.getElementsByTagName("link").length, style: /red/.test(r.getAttribute("style")), hrefNormalized: r.getAttribute("href") === "/a", opacity: /^0.55$/.test(r.style.opacity), cssFloat: !!r.style.cssFloat, checkOn: o.value === "on", optSelected: s.selected, deleteExpando: !0, optDisabled: !1, checkClone: !1, noCloneEvent: !0, noCloneChecked: !0, boxModel: null, inlineBlockNeedsLayout: !1, shrinkWrapBlocks: !1, reliableHiddenOffsets: !0, reliableMarginRight: !0 }, o.checked = !0, A.support.noCloneChecked = o.cloneNode(!0).checked, i.disabled = !0, A.support.optDisabled = !s.disabled; var u = null; A.support.scriptEval = function () { if (u === null) { var t = L.documentElement, n = L.createElement("script"), r = "script" + A.now(); try { n.appendChild(L.createTextNode("window." + r + "=1;")) } catch (i) { } t.insertBefore(n, t.firstChild), e[r] ? (u = !0, delete e[r]) : u = !1, t.removeChild(n) } return u }; try { delete t.test } catch (a) { A.support.deleteExpando = !1 } !t.addEventListener && t.attachEvent && t.fireEvent && (t.attachEvent("onclick", function c() { A.support.noCloneEvent = !1, t.detachEvent("onclick", c) }), t.cloneNode(!0).fireEvent("onclick")), t = L.createElement("div"), t.innerHTML = "<input type='radio' name='radiotest' checked='checked'/>"; var f = L.createDocumentFragment(); f.appendChild(t.firstChild), A.support.checkClone = f.cloneNode(!0).cloneNode(!0).lastChild.checked, A(function () { var e = L.createElement("div"), t = L.getElementsByTagName("body")[0]; if (t) { e.style.width = e.style.paddingLeft = "1px", t.appendChild(e), A.boxModel = A.support.boxModel = e.offsetWidth === 2, "zoom" in e.style && (e.style.display = "inline", e.style.zoom = 1, A.support.inlineBlockNeedsLayout = e.offsetWidth === 2, e.style.display = "", e.innerHTML = "<div style='width:4px;'></div>", A.support.shrinkWrapBlocks = e.offsetWidth !== 2), e.innerHTML = "<table><tr><td style='padding:0;border:0;display:none'></td><td>t</td></tr></table>"; var n = e.getElementsByTagName("td"); A.support.reliableHiddenOffsets = n[0].offsetHeight === 0, n[0].style.display = "", n[1].style.display = "none", A.support.reliableHiddenOffsets = A.support.reliableHiddenOffsets && n[0].offsetHeight === 0, e.innerHTML = "", L.defaultView && L.defaultView.getComputedStyle && (e.style.width = "1px", e.style.marginRight = "0", A.support.reliableMarginRight = (parseInt(L.defaultView.getComputedStyle(e, null).marginRight, 10) || 0) === 0), t.removeChild(e).style.display = "none", e = n = null } }); var l = function (e) { var t = L.createElement("div"); e = "on" + e; if (!t.attachEvent) return !0; var n = e in t; n || (t.setAttribute(e, "return;"), n = typeof t[e] === "function"); return n }; A.support.submitBubbles = l("submit"), A.support.changeBubbles = l("change"), t = n = r = null } }(); var _ = /^(?:\{.*\}|\[.*\])$/; A.extend({ cache: {}, uuid: 0, expando: "jQuery" + (A.fn.jquery + Math.random()).replace(/\D/g, ""), noData: { embed: !0, object: "clsid:D27CDB6E-AE6D-11cf-96B8-444553540000", applet: !0 }, hasData: function (e) { e = e.nodeType ? A.cache[e[A.expando]] : e[A.expando]; return !!e && !C(e) }, data: function (e, n, r, i) { if (A.acceptData(e)) { var s = A.expando, o = typeof n === "string", u, a = e.nodeType, f = a ? A.cache : e, l = a ? e[A.expando] : e[A.expando] && A.expando; if ((!l || i && l && !f[l][s]) && o && r === t) return; l || (a ? e[A.expando] = l = ++A.uuid : l = A.expando), f[l] || (f[l] = {}, a || (f[l].toJSON = A.noop)); if (typeof n === "object" || typeof n === "function") i ? f[l][s] = A.extend(f[l][s], n) : f[l] = A.extend(f[l], n); u = f[l], i && (u[s] || (u[s] = {}), u = u[s]), r !== t && (u[n] = r); if (n === "events" && !u[n]) return u[s] && u[s].events; return o ? u[n] : u } }, removeData: function (t, n, r) { if (A.acceptData(t)) { var i = A.expando, s = t.nodeType, o = s ? A.cache : t, u = s ? t[A.expando] : A.expando; if (!o[u]) return; if (n) { var a = r ? o[u][i] : o[u]; if (a) { delete a[n]; if (!C(a)) return } } if (r) { delete o[u][i]; if (!C(o[u])) return } var f = o[u][i]; A.support.deleteExpando || o != e ? delete o[u] : o[u] = null, f ? (o[u] = {}, s || (o[u].toJSON = A.noop), o[u][i] = f) : s && (A.support.deleteExpando ? delete t[A.expando] : t.removeAttribute ? t.removeAttribute(A.expando) : t[A.expando] = null) } }, _data: function (e, t, n) { return A.data(e, t, n, !0) }, acceptData: function (e) { if (e.nodeName) { var t = A.noData[e.nodeName.toLowerCase()]; if (t) return t !== !0 && e.getAttribute("classid") === t } return !0 } }), A.fn.extend({ data: function (e, n) { var r = null; if (typeof e === "undefined") { if (this.length) { r = A.data(this[0]); if (this[0].nodeType === 1) { var i = this[0].attributes, s; for (var o = 0, u = i.length; o < u; o++) s = i[o].name, s.indexOf("data-") === 0 && (s = s.substr(5), k(this[0], s, r[s])) } } return r } if (typeof e === "object") return this.each(function () { A.data(this, e) }); var a = e.split("."); a[1] = a[1] ? "." + a[1] : ""; if (n === t) { r = this.triggerHandler("getData" + a[1] + "!", [a[0]]), r === t && this.length && (r = A.data(this[0], e), r = k(this[0], e, r)); return r === t && a[1] ? this.data(a[0]) : r } return this.each(function () { var t = A(this), r = [a[0], n]; t.triggerHandler("setData" + a[1] + "!", r), A.data(this, e, n), t.triggerHandler("changeData" + a[1] + "!", r) }) }, removeData: function (e) { return this.each(function () { A.removeData(this, e) }) } }), A.extend({ queue: function (e, t, n) { if (e) { t = (t || "fx") + "queue"; var r = A._data(e, t); if (!n) return r || []; !r || A.isArray(n) ? r = A._data(e, t, A.makeArray(n)) : r.push(n); return r } }, dequeue: function (e, t) { t = t || "fx"; var n = A.queue(e, t), r = n.shift(); r === "inprogress" && (r = n.shift()), r && (t === "fx" && n.unshift("inprogress"), r.call(e, function () { A.dequeue(e, t) })), n.length || A.removeData(e, t + "queue", !0) } }), A.fn.extend({ queue: function (e, n) { typeof e !== "string" && (n = e, e = "fx"); if (n === t) return A.queue(this[0], e); return this.each(function (t) { var r = A.queue(this, e, n); e === "fx" && r[0] !== "inprogress" && A.dequeue(this, e) }) }, dequeue: function (e) { return this.each(function () { A.dequeue(this, e) }) }, delay: function (e, t) { e = A.fx ? A.fx.speeds[e] || e : e, t = t || "fx"; return this.queue(t, function () { var n = this; setTimeout(function () { A.dequeue(n, t) }, e) }) }, clearQueue: function (e) { return this.queue(e || "fx", []) } }); var D = /[\n\t\r]/g, P = /\s+/, H = /\r/g, B = /^(?:href|src|style)$/, j = /^(?:button|input)$/i, F = /^(?:button|input|object|select|textarea)$/i, I = /^a(?:rea)?$/i, q = /^(?:radio|checkbox)$/i; A.props = { "for": "htmlFor", "class": "className", readonly: "readOnly", maxlength: "maxLength", cellspacing: "cellSpacing", rowspan: "rowSpan", colspan: "colSpan", tabindex: "tabIndex", usemap: "useMap", frameborder: "frameBorder" }, A.fn.extend({ attr: function (e, t) { return A.access(this, e, t, !0, A.attr) }, removeAttr: function (e, t) { return this.each(function () { A.attr(this, e, ""), this.nodeType === 1 && this.removeAttribute(e) }) }, addClass: function (e) { if (A.isFunction(e)) return this.each(function (t) { var n = A(this); n.addClass(e.call(this, t, n.attr("class"))) }); if (e && typeof e === "string") { var t = (e || "").split(P); for (var n = 0, r = this.length; n < r; n++) { var i = this[n]; if (i.nodeType === 1) if (i.className) { var s = " " + i.className + " ", o = i.className; for (var u = 0, a = t.length; u < a; u++) s.indexOf(" " + t[u] + " ") < 0 && (o += " " + t[u]); i.className = A.trim(o) } else i.className = e } } return this }, removeClass: function (e) { if (A.isFunction(e)) return this.each(function (t) { var n = A(this); n.removeClass(e.call(this, t, n.attr("class"))) }); if (e && typeof e === "string" || e === t) { var n = (e || "").split(P); for (var r = 0, i = this.length; r < i; r++) { var s = this[r]; if (s.nodeType === 1 && s.className) if (e) { var o = (" " + s.className + " ").replace(D, " "); for (var u = 0, a = n.length; u < a; u++) o = o.replace(" " + n[u] + " ", " "); s.className = A.trim(o) } else s.className = "" } } return this }, toggleClass: function (e, t) { var n = typeof e, r = typeof t === "boolean"; if (A.isFunction(e)) return this.each(function (n) { var r = A(this); r.toggleClass(e.call(this, n, r.attr("class"), t), t) }); return this.each(function () { if (n === "string") { var i, s = 0, o = A(this), u = t, a = e.split(P); while (i = a[s++]) u = r ? u : !o.hasClass(i), o[u ? "addClass" : "removeClass"](i) } else if (n === "undefined" || n === "boolean") this.className && A._data(this, "__className__", this.className), this.className = this.className || e === !1 ? "" : A._data(this, "__className__") || "" }) }, hasClass: function (e) { var t = " " + e + " "; for (var n = 0, r = this.length; n < r; n++) if ((" " + this[n].className + " ").replace(D, " ").indexOf(t) > -1) return !0; return !1 }, val: function (e) { if (!arguments.length) { var n = this[0]; if (n) { if (A.nodeName(n, "option")) { var r = n.attributes.value; return !r || r.specified ? n.value : n.text } if (A.nodeName(n, "select")) { var i = n.selectedIndex, s = [], o = n.options, u = n.type === "select-one"; if (i < 0) return null; for (var a = u ? i : 0, f = u ? i + 1 : o.length; a < f; a++) { var l = o[a]; if (l.selected && (A.support.optDisabled ? !l.disabled : l.getAttribute("disabled") === null) && (!l.parentNode.disabled || !A.nodeName(l.parentNode, "optgroup"))) { e = A(l).val(); if (u) return e; s.push(e) } } if (u && !s.length && o.length) return A(o[i]).val(); return s } if (q.test(n.type) && !A.support.checkOn) return n.getAttribute("value") === null ? "on" : n.value; return (n.value || "").replace(H, "") } return t } var c = A.isFunction(e); return this.each(function (t) { var n = A(this), r = e; if (this.nodeType === 1) { c && (r = e.call(this, t, n.val())), r == null ? r = "" : typeof r === "number" ? r += "" : A.isArray(r) && (r = A.map(r, function (e) { return e == null ? "" : e + "" })); if (A.isArray(r) && q.test(this.type)) this.checked = A.inArray(n.val(), r) >= 0; else if (A.nodeName(this, "select")) { var i = A.makeArray(r); A("option", this).each(function () { this.selected = A.inArray(A(this).val(), i) >= 0 }), i.length || (this.selectedIndex = -1) } else this.value = r } }) } }), A.extend({ attrFn: { val: !0, css: !0, html: !0, text: !0, data: !0, width: !0, height: !0, offset: !0 }, attr: function (e, n, r, i) { if (!e || e.nodeType === 3 || e.nodeType === 8 || e.nodeType === 2) return t; if (i && n in A.attrFn) return A(e)[n](r); var s = e.nodeType !== 1 || !A.isXMLDoc(e), o = r !== t; n = s && A.props[n] || n; if (e.nodeType === 1) { var u = B.test(n); if (n === "selected" && !A.support.optSelected) { var a = e.parentNode; a && (a.selectedIndex, a.parentNode && a.parentNode.selectedIndex) } if ((n in e || e[n] !== t) && s && !u) { o && (n === "type" && j.test(e.nodeName) && e.parentNode && A.error("type property can't be changed"), r === null ? e.nodeType === 1 && e.removeAttribute(n) : e[n] = r); if (A.nodeName(e, "form") && e.getAttributeNode(n)) return e.getAttributeNode(n).nodeValue; if (n === "tabIndex") { var f = e.getAttributeNode("tabIndex"); return f && f.specified ? f.value : F.test(e.nodeName) || I.test(e.nodeName) && e.href ? 0 : t } return e[n] } if (!A.support.style && s && n === "style") { o && (e.style.cssText = "" + r); return e.style.cssText } o && e.setAttribute(n, "" + r); if (!e.attributes[n] && e.hasAttribute && !e.hasAttribute(n)) return t; var l = !A.support.hrefNormalized && s && u ? e.getAttribute(n, 2) : e.getAttribute(n); return l === null ? t : l } o && (e[n] = r); return e[n] } }); var R = /\.(.*)$/, U = /^(?:textarea|input|select)$/i, z = /\./g, W = / /g, X = /[^\w\s.|`]/g, V = function (e) { return e.replace(X, "\\$&") }; A.event = { add: function (n, r, i, s) { if (n.nodeType !== 3 && n.nodeType !== 8) { try { A.isWindow(n) && n !== e && !n.frameElement && (n = e) } catch (o) { } if (i === !1) i = N; else if (!i) return; var u, a; i.handler && (u = i, i = u.handler), i.guid || (i.guid = A.guid++); var f = A._data(n); if (!f) return; var l = f.events, c = f.handle; l || (f.events = l = {}), c || (f.handle = c = function (e) { return typeof A !== "undefined" && A.event.triggered !== e.type ? A.event.handle.apply(c.elem, arguments) : t }), c.elem = n, r = r.split(" "); var h, p = 0, d; while (h = r[p++]) { a = u ? A.extend({}, u) : { handler: i, data: s }, h.indexOf(".") > -1 ? (d = h.split("."), h = d.shift(), a.namespace = d.slice(0).sort().join(".")) : (d = [], a.namespace = ""), a.type = h, a.guid || (a.guid = i.guid); var v = l[h], m = A.event.special[h] || {}; if (!v) { v = l[h] = []; if (!m.setup || m.setup.call(n, s, d, c) === !1) n.addEventListener ? n.addEventListener(h, c, !1) : n.attachEvent && n.attachEvent("on" + h, c) } m.add && (m.add.call(n, a), a.handler.guid || (a.handler.guid = i.guid)), v.push(a), A.event.global[h] = !0 } n = null } }, global: {}, remove: function (e, n, r, i) { if (e.nodeType !== 3 && e.nodeType !== 8) { r === !1 && (r = N); var s, o, u, a, f = 0, l, c, h, p, d, v, m, g = A.hasData(e) && A._data(e), y = g && g.events; if (!g || !y) return; n && n.type && (r = n.handler, n = n.type); if (!n || typeof n === "string" && n.charAt(0) === ".") { n = n || ""; for (o in y) A.event.remove(e, o + n); return } n = n.split(" "); while (o = n[f++]) { m = o, v = null, l = o.indexOf(".") < 0, c = [], l || (c = o.split("."), o = c.shift(), h = new RegExp("(^|\\.)" + A.map(c.slice(0).sort(), V).join("\\.(?:.*\\.)?") + "(\\.|$)")), d = y[o]; if (!d) continue; if (!r) { for (a = 0; a < d.length; a++) { v = d[a]; if (l || h.test(v.namespace)) A.event.remove(e, m, v.handler, a), d.splice(a--, 1) } continue } p = A.event.special[o] || {}; for (a = i || 0; a < d.length; a++) { v = d[a]; if (r.guid === v.guid) { if (l || h.test(v.namespace)) i == null && d.splice(a--, 1), p.remove && p.remove.call(e, v); if (i != null) break } } if (d.length === 0 || i != null && d.length === 1) (!p.teardown || p.teardown.call(e, c) === !1) && A.removeEvent(e, o, g.handle), s = null, delete y[o] } if (A.isEmptyObject(y)) { var b = g.handle; b && (b.elem = null), delete g.events, delete g.handle, A.isEmptyObject(g) && A.removeData(e, t, !0) } } }, trigger: function (e, n, r) { var i = e.type || e, s = arguments[3]; if (!s) { e = typeof e === "object" ? e[A.expando] ? e : A.extend(A.Event(i), e) : A.Event(i), i.indexOf("!") >= 0 && (e.type = i = i.slice(0, -1), e.exclusive = !0), r || (e.stopPropagation(), A.event.global[i] && A.each(A.cache, function () { var t = A.expando, r = this[t]; r && r.events && r.events[i] && A.event.trigger(e, n, r.handle.elem) })); if (!r || r.nodeType === 3 || r.nodeType === 8) return t; e.result = t, e.target = r, n = A.makeArray(n), n.unshift(e) } e.currentTarget = r; var o = A._data(r, "handle"); o && o.apply(r, n); var u = r.parentNode || r.ownerDocument; try { r && r.nodeName && A.noData[r.nodeName.toLowerCase()] || r["on" + i] && r["on" + i].apply(r, n) === !1 && (e.result = !1, e.preventDefault()) } catch (a) { } if (!e.isPropagationStopped() && u) A.event.trigger(e, n, u, !0); else if (!e.isDefaultPrevented()) { var f, l = e.target, c = i.replace(R, ""), h = A.nodeName(l, "a") && c === "click", p = A.event.special[c] || {}; if ((!p._default || p._default.call(r, e) === !1) && !h && !(l && l.nodeName && A.noData[l.nodeName.toLowerCase()])) { try { l[c] && (f = l["on" + c], f && (l["on" + c] = null), A.event.triggered = e.type, l[c]()) } catch (d) { } f && (l["on" + c] = f), A.event.triggered = t } } }, handle: function (n) { var r, i, s, o, u, a = [], f = A.makeArray(arguments); n = f[0] = A.event.fix(n || e.event), n.currentTarget = this, r = n.type.indexOf(".") < 0 && !n.exclusive, r || (s = n.type.split("."), n.type = s.shift(), a = s.slice(0).sort(), o = new RegExp("(^|\\.)" + a.join("\\.(?:.*\\.)?") + "(\\.|$)")), n.namespace = n.namespace || a.join("."), u = A._data(this, "events"), i = (u || {})[n.type]; if (u && i) { i = i.slice(0); for (var l = 0, c = i.length; l < c; l++) { var h = i[l]; if (r || o.test(h.namespace)) { n.handler = h.handler, n.data = h.data, n.handleObj = h; var p = h.handler.apply(this, f); p !== t && (n.result = p, p === !1 && (n.preventDefault(), n.stopPropagation())); if (n.isImmediatePropagationStopped()) break } } } return n.result }, props: "altKey attrChange attrName bubbles button cancelable charCode clientX clientY ctrlKey currentTarget data detail eventPhase fromElement handler keyCode layerX layerY metaKey newValue offsetX offsetY pageX pageY prevValue relatedNode relatedTarget screenX screenY shiftKey srcElement target toElement view wheelDelta which".split(" "), fix: function (e) { if (e[A.expando]) return e; var n = e; e = A.Event(n); for (var r = this.props.length, i; r;) i = this.props[--r], e[i] = n[i]; e.target || (e.target = e.srcElement || L), e.target.nodeType === 3 && (e.target = e.target.parentNode), !e.relatedTarget && e.fromElement && (e.relatedTarget = e.fromElement === e.target ? e.toElement : e.fromElement); if (e.pageX == null && e.clientX != null) { var s = L.documentElement, o = L.body; e.pageX = e.clientX + (s && s.scrollLeft || o && o.scrollLeft || 0) - (s && s.clientLeft || o && o.clientLeft || 0), e.pageY = e.clientY + (s && s.scrollTop || o && o.scrollTop || 0) - (s && s.clientTop || o && o.clientTop || 0) } e.which == null && (e.charCode != null || e.keyCode != null) && (e.which = e.charCode != null ? e.charCode : e.keyCode), !e.metaKey && e.ctrlKey && (e.metaKey = e.ctrlKey), !e.which && e.button !== t && (e.which = e.button & 1 ? 1 : e.button & 2 ? 3 : e.button & 4 ? 2 : 0); return e }, guid: 1e8, proxy: A.proxy, special: { ready: { setup: A.bindReady, teardown: A.noop }, live: { add: function (e) { A.event.add(this, E(e.origType, e.selector), A.extend({}, e, { handler: S, guid: e.handler.guid })) }, remove: function (e) { A.event.remove(this, E(e.origType, e.selector), e) } }, beforeunload: { setup: function (e, t, n) { A.isWindow(this) && (this.onbeforeunload = n) }, teardown: function (e, t) { this.onbeforeunload === t && (this.onbeforeunload = null) } } } }, A.removeEvent = L.removeEventListener ? function (e, t, n) { e.removeEventListener && e.removeEventListener(t, n, !1) } : function (e, t, n) { e.detachEvent && e.detachEvent("on" + t, n) }, A.Event = function (e) { if (!this.preventDefault) return new A.Event(e); e && e.type ? (this.originalEvent = e, this.type = e.type, this.isDefaultPrevented = e.defaultPrevented || e.returnValue === !1 || e.getPreventDefault && e.getPreventDefault() ? T : N) : this.type = e, this.timeStamp = A.now(), this[A.expando] = !0 }, A.Event.prototype = { preventDefault: function () { this.isDefaultPrevented = T; var e = this.originalEvent; e && (e.preventDefault ? e.preventDefault() : e.returnValue = !1) }, stopPropagation: function () { this.isPropagationStopped = T; var e = this.originalEvent; e && (e.stopPropagation && e.stopPropagation(), e.cancelBubble = !0) }, stopImmediatePropagation: function () { this.isImmediatePropagationStopped = T, this.stopPropagation() }, isDefaultPrevented: N, isPropagationStopped: N, isImmediatePropagationStopped: N }; var $ = function (e) { var t = e.relatedTarget; try { if (t && t !== L && !t.parentNode) return; while (t && t !== this) t = t.parentNode; t !== this && (e.type = e.data, A.event.handle.apply(this, arguments)) } catch (n) { } }, J = function (e) { e.type = e.data, A.event.handle.apply(this, arguments) }; A.each({ mouseenter: "mouseover", mouseleave: "mouseout" }, function (e, t) { A.event.special[e] = { setup: function (n) { A.event.add(this, t, n && n.selector ? J : $, e) }, teardown: function (e) { A.event.remove(this, t, e && e.selector ? J : $) } } }), A.support.submitBubbles || (A.event.special.submit = { setup: function (e, t) { if (this.nodeName && this.nodeName.toLowerCase() !== "form") A.event.add(this, "click.specialSubmit", function (e) { var t = e.target, n = t.type; (n === "submit" || n === "image") && A(t).closest("form").length && x("submit", this, arguments) }), A.event.add(this, "keypress.specialSubmit", function (e) { var t = e.target, n = t.type; (n === "text" || n === "password") && A(t).closest("form").length && e.keyCode === 13 && x("submit", this, arguments) }); else return !1 }, teardown: function (e) { A.event.remove(this, ".specialSubmit") } }); if (!A.support.changeBubbles) { var K, Q = function (e) { var t = e.type, n = e.value; t === "radio" || t === "checkbox" ? n = e.checked : t === "select-multiple" ? n = e.selectedIndex > -1 ? A.map(e.options, function (e) { return e.selected }).join("-") : "" : e.nodeName.toLowerCase() === "select" && (n = e.selectedIndex); return n }, G = function (n) { var r = n.target, i, s; if (U.test(r.nodeName) && !r.readOnly) { i = A._data(r, "_change_data"), s = Q(r), (n.type !== "focusout" || r.type !== "radio") && A._data(r, "_change_data", s); if (i === t || s === i) return; if (i != null || s) n.type = "change", n.liveFired = t, A.event.trigger(n, arguments[1], r) } }; A.event.special.change = { filters: { focusout: G, beforedeactivate: G, click: function (e) { var t = e.target, n = t.type; (n === "radio" || n === "checkbox" || t.nodeName.toLowerCase() === "select") && G.call(this, e) }, keydown: function (e) { var t = e.target, n = t.type; (e.keyCode === 13 && t.nodeName.toLowerCase() !== "textarea" || e.keyCode === 32 && (n === "checkbox" || n === "radio") || n === "select-multiple") && G.call(this, e) }, beforeactivate: function (e) { var t = e.target; A._data(t, "_change_data", Q(t)) } }, setup: function (e, t) { if (this.type === "file") return !1; for (var n in K) A.event.add(this, n + ".specialChange", K[n]); return U.test(this.nodeName) }, teardown: function (e) { A.event.remove(this, ".specialChange"); return U.test(this.nodeName) } }, K = A.event.special.change.filters, K.focus = K.beforeactivate } L.addEventListener && A.each({ focus: "focusin", blur: "focusout" }, function (e, t) { function n(e) { var n = A.event.fix(e); n.type = t, n.originalEvent = {}, A.event.trigger(n, null, n.target), n.isDefaultPrevented() && e.preventDefault() } var r = 0; A.event.special[t] = { setup: function () { r++ === 0 && L.addEventListener(e, n, !0) }, teardown: function () { --r === 0 && L.removeEventListener(e, n, !0) } } }), A.each(["bind", "one"], function (e, n) { A.fn[n] = function (e, r, i) { if (typeof e === "object") { for (var s in e) this[n](s, r, e[s], i); return this } if (A.isFunction(r) || r === !1) i = r, r = t; var o = n === "one" ? A.proxy(i, function (e) { A(this).unbind(e, o); return i.apply(this, arguments) }) : i; if (e === "unload" && n !== "one") this.one(e, r, i); else for (var u = 0, a = this.length; u < a; u++) A.event.add(this[u], e, o, r); return this } }), A.fn.extend({ unbind: function (e, t) { if (typeof e !== "object" || e.preventDefault) for (var n = 0, r = this.length; n < r; n++) A.event.remove(this[n], e, t); else for (var i in e) this.unbind(i, e[i]); return this }, delegate: function (e, t, n, r) { return this.live(t, n, r, e) }, undelegate: function (e, t, n) { return arguments.length === 0 ? this.unbind("live") : this.die(t, null, n, e) }, trigger: function (e, t) { return this.each(function () { A.event.trigger(e, t, this) }) }, triggerHandler: function (e, t) { if (this[0]) { var n = A.Event(e); n.preventDefault(), n.stopPropagation(), A.event.trigger(n, t, this[0]); return n.result } }, toggle: function (e) { var t = arguments, n = 1; while (n < t.length) A.proxy(e, t[n++]); return this.click(A.proxy(e, function (r) { var i = (A._data(this, "lastToggle" + e.guid) || 0) % n; A._data(this, "lastToggle" + e.guid, i + 1), r.preventDefault(); return t[i].apply(this, arguments) || !1 })) }, hover: function (e, t) { return this.mouseenter(e).mouseleave(t || e) } }); var Y = { focus: "focusin", blur: "focusout", mouseenter: "mouseover", mouseleave: "mouseout" }; A.each(["live", "die"], function (e, n) { A.fn[n] = function (e, r, i, s) { var o, u = 0, a, f, l, c = s || this.selector, h = s ? this : A(this.context); if (typeof e === "object" && !e.preventDefault) { for (var p in e) h[n](p, r, e[p], c); return this } A.isFunction(r) && (i = r, r = t), e = (e || "").split(" "); while ((o = e[u++]) != null) { a = R.exec(o), f = "", a && (f = a[0], o = o.replace(R, "")); if (o === "hover") { e.push("mouseenter" + f, "mouseleave" + f); continue } l = o, o === "focus" || o === "blur" ? (e.push(Y[o] + f), o = o + f) : o = (Y[o] || o) + f; if (n === "live") for (var d = 0, v = h.length; d < v; d++) A.event.add(h[d], "live." + E(o, c), { data: r, selector: c, handler: i, origType: o, origHandler: i, preType: l }); else h.unbind("live." + E(o, c), i) } return this } }), A.each("blur focus focusin focusout load resize scroll unload click dblclick mousedown mouseup mousemove mouseover mouseout mouseenter mouseleave change select submit keydown keypress keyup error".split(" "), function (e, t) { A.fn[t] = function (e, n) { n == null && (n = e, e = null); return arguments.length > 0 ? this.bind(t, e, n) : this.trigger(t) }, A.attrFn && (A.attrFn[t] = !0) }), function () { function e(e, t, n, r, i, s) { for (var o = 0, u = r.length; o < u; o++) { var a = r[o]; if (a) { var f = !1; a = a[e]; while (a) { if (a.sizcache === n) { f = r[a.sizset]; break } if (a.nodeType === 1) { s || (a.sizcache = n, a.sizset = o); if (typeof t !== "string") { if (a === t) { f = !0; break } } else if (l.filter(t, [a]).length > 0) { f = a; break } } a = a[e] } r[o] = f } } } function n(e, t, n, r, i, s) { for (var o = 0, u = r.length; o < u; o++) { var a = r[o]; if (a) { var f = !1; a = a[e]; while (a) { if (a.sizcache === n) { f = r[a.sizset]; break } a.nodeType === 1 && !s && (a.sizcache = n, a.sizset = o); if (a.nodeName.toLowerCase() === t) { f = a; break } a = a[e] } r[o] = f } } } var r = /((?:\((?:\([^()]+\)|[^()]+)+\)|\[(?:\[[^\[\]]*\]|['"][^'"]*['"]|[^\[\]'"]+)+\]|\\.|[^ >+~,(\[\\]+)+|[>+~])(\s*,\s*)?((?:.|\r|\n)*)/g, i = 0, s = Object.prototype.toString, o = !1, u = !0, a = /\\/g, f = /\W/;[0, 0].sort(function () { u = !1; return 0 }); var l = function (e, t, n, i) { n = n || [], t = t || L; var o = t; if (t.nodeType !== 1 && t.nodeType !== 9) return []; if (!e || typeof e !== "string") return n; var u, a, f, p, d, m, g, y, w = !0, E = l.isXML(t), S = [], x = e; do { r.exec(""), u = r.exec(x); if (u) { x = u[3], S.push(u[1]); if (u[2]) { p = u[3]; break } } } while (u); if (S.length > 1 && h.exec(e)) if (S.length === 2 && c.relative[S[0]]) a = b(S[0] + S[1], t); else { a = c.relative[S[0]] ? [t] : l(S.shift(), t); while (S.length) e = S.shift(), c.relative[e] && (e += S.shift()), a = b(e, a) } else { !i && S.length > 1 && t.nodeType === 9 && !E && c.match.ID.test(S[0]) && !c.match.ID.test(S[S.length - 1]) && (d = l.find(S.shift(), t, E), t = d.expr ? l.filter(d.expr, d.set)[0] : d.set[0]); if (t) { d = i ? { expr: S.pop(), set: v(i) } : l.find(S.pop(), S.length === 1 && (S[0] === "~" || S[0] === "+") && t.parentNode ? t.parentNode : t, E), a = d.expr ? l.filter(d.expr, d.set) : d.set, S.length > 0 ? f = v(a) : w = !1; while (S.length) m = S.pop(), g = m, c.relative[m] ? g = S.pop() : m = "", g == null && (g = t), c.relative[m](f, g, E) } else f = S = [] } f || (f = a), f || l.error(m || e); if (s.call(f) === "[object Array]") if (w) if (t && t.nodeType === 1) for (y = 0; f[y] != null; y++) f[y] && (f[y] === !0 || f[y].nodeType === 1 && l.contains(t, f[y])) && n.push(a[y]); else for (y = 0; f[y] != null; y++) f[y] && f[y].nodeType === 1 && n.push(a[y]); else n.push.apply(n, f); else v(f, n); p && (l(p, o, n, i), l.uniqueSort(n)); return n }; l.uniqueSort = function (e) { if (g) { o = u, e.sort(g); if (o) for (var t = 1; t < e.length; t++) e[t] === e[t - 1] && e.splice(t--, 1) } return e }, l.matches = function (e, t) { return l(e, null, null, t) }, l.matchesSelector = function (e, t) { return l(t, null, null, [e]).length > 0 }, l.find = function (e, t, n) { var r; if (!e) return []; for (var i = 0, s = c.order.length; i < s; i++) { var o, u = c.order[i]; if (o = c.leftMatch[u].exec(e)) { var f = o[1]; o.splice(1, 1); if (f.substr(f.length - 1) !== "\\") { o[1] = (o[1] || "").replace(a, ""), r = c.find[u](o, t, n); if (r != null) { e = e.replace(c.match[u], ""); break } } } } r || (r = typeof t.getElementsByTagName !== "undefined" ? t.getElementsByTagName("*") : []); return { set: r, expr: e } }, l.filter = function (e, n, r, i) { var s, o, u = e, a = [], f = n, h = n && n[0] && l.isXML(n[0]); while (e && n.length) { for (var p in c.filter) if ((s = c.leftMatch[p].exec(e)) != null && s[2]) { var d, v, m = c.filter[p], g = s[1]; o = !1, s.splice(1, 1); if (g.substr(g.length - 1) === "\\") continue; f === a && (a = []); if (c.preFilter[p]) { s = c.preFilter[p](s, f, r, a, i, h); if (s) { if (s === !0) continue } else o = d = !0 } if (s) for (var y = 0; (v = f[y]) != null; y++) if (v) { d = m(v, s, y, f); var b = i ^ !!d; r && d != null ? b ? o = !0 : f[y] = !1 : b && (a.push(v), o = !0) } if (d !== t) { r || (f = a), e = e.replace(c.match[p], ""); if (!o) return []; break } } if (e === u) if (o == null) l.error(e); else break; u = e } return f }, l.error = function (e) { throw "Syntax error, unrecognized expression: " + e }; var c = l.selectors = { order: ["ID", "NAME", "TAG"], match: { ID: /#((?:[\w\u00c0-\uFFFF\-]|\\.)+)/, CLASS: /\.((?:[\w\u00c0-\uFFFF\-]|\\.)+)/, NAME: /\[name=['"]*((?:[\w\u00c0-\uFFFF\-]|\\.)+)['"]*\]/, ATTR: /\[\s*((?:[\w\u00c0-\uFFFF\-]|\\.)+)\s*(?:(\S?=)\s*(?:(['"])(.*?)\3|(#?(?:[\w\u00c0-\uFFFF\-]|\\.)*)|)|)\s*\]/, TAG: /^((?:[\w\u00c0-\uFFFF\*\-]|\\.)+)/, CHILD: /:(only|nth|last|first)-child(?:\(\s*(even|odd|(?:[+\-]?\d+|(?:[+\-]?\d*)?n\s*(?:[+\-]\s*\d+)?))\s*\))?/, POS: /:(nth|eq|gt|lt|first|last|even|odd)(?:\((\d*)\))?(?=[^\-]|$)/, PSEUDO: /:((?:[\w\u00c0-\uFFFF\-]|\\.)+)(?:\((['"]?)((?:\([^\)]+\)|[^\(\)]*)+)\2\))?/ }, leftMatch: {}, attrMap: { "class": "className", "for": "htmlFor" }, attrHandle: { href: function (e) { return e.getAttribute("href") }, type: function (e) { return e.getAttribute("type") } }, relative: { "+": function (e, t) { var n = typeof t === "string", r = n && !f.test(t), i = n && !r; r && (t = t.toLowerCase()); for (var s = 0, o = e.length, u; s < o; s++) if (u = e[s]) { while ((u = u.previousSibling) && u.nodeType !== 1) { } e[s] = i || u && u.nodeName.toLowerCase() === t ? u || !1 : u === t } i && l.filter(t, e, !0) }, ">": function (e, t) { var n, r = typeof t === "string", i = 0, s = e.length; if (r && !f.test(t)) { t = t.toLowerCase(); for (; i < s; i++) { n = e[i]; if (n) { var o = n.parentNode; e[i] = o.nodeName.toLowerCase() === t ? o : !1 } } } else { for (; i < s; i++) n = e[i], n && (e[i] = r ? n.parentNode : n.parentNode === t); r && l.filter(t, e, !0) } }, "": function (t, r, s) { var o, u = i++, a = e; typeof r === "string" && !f.test(r) && (r = r.toLowerCase(), o = r, a = n), a("parentNode", r, u, t, o, s) }, "~": function (t, r, s) { var o, u = i++, a = e; typeof r === "string" && !f.test(r) && (r = r.toLowerCase(), o = r, a = n), a("previousSibling", r, u, t, o, s) } }, find: { ID: function (e, t, n) { if (typeof t.getElementById !== "undefined" && !n) { var r = t.getElementById(e[1]); return r && r.parentNode ? [r] : [] } }, NAME: function (e, t) { if (typeof t.getElementsByName !== "undefined") { var n = [], r = t.getElementsByName(e[1]); for (var i = 0, s = r.length; i < s; i++) r[i].getAttribute("name") === e[1] && n.push(r[i]); return n.length === 0 ? null : n } }, TAG: function (e, t) { if (typeof t.getElementsByTagName !== "undefined") return t.getElementsByTagName(e[1]) } }, preFilter: { CLASS: function (e, t, n, r, i, s) { e = " " + e[1].replace(a, "") + " "; if (s) return e; for (var o = 0, u; (u = t[o]) != null; o++) u && (i ^ (u.className && (" " + u.className + " ").replace(/[\t\n\r]/g, " ").indexOf(e) >= 0) ? n || r.push(u) : n && (t[o] = !1)); return !1 }, ID: function (e) { return e[1].replace(a, "") }, TAG: function (e, t) { return e[1].replace(a, "").toLowerCase() }, CHILD: function (e) { if (e[1] === "nth") { e[2] || l.error(e[0]), e[2] = e[2].replace(/^\+|\s*/g, ""); var t = /(-?)(\d*)(?:n([+\-]?\d*))?/.exec(e[2] === "even" && "2n" || e[2] === "odd" && "2n+1" || !/\D/.test(e[2]) && "0n+" + e[2] || e[2]); e[2] = t[1] + (t[2] || 1) - 0, e[3] = t[3] - 0 } else e[2] && l.error(e[0]); e[0] = i++; return e }, ATTR: function (e, t, n, r, i, s) { var o = e[1] = e[1].replace(a, ""); !s && c.attrMap[o] && (e[1] = c.attrMap[o]), e[4] = (e[4] || e[5] || "").replace(a, ""), e[2] === "~=" && (e[4] = " " + e[4] + " "); return e }, PSEUDO: function (e, t, n, i, s) { if (e[1] === "not") if ((r.exec(e[3]) || "").length > 1 || /^\w/.test(e[3])) e[3] = l(e[3], null, null, t); else { var o = l.filter(e[3], t, n, !0 ^ s); n || i.push.apply(i, o); return !1 } else if (c.match.POS.test(e[0]) || c.match.CHILD.test(e[0])) return !0; return e }, POS: function (e) { e.unshift(!0); return e } }, filters: { enabled: function (e) { return e.disabled === !1 && e.type !== "hidden" }, disabled: function (e) { return e.disabled === !0 }, checked: function (e) { return e.checked === !0 }, selected: function (e) { e.parentNode && e.parentNode.selectedIndex; return e.selected === !0 }, parent: function (e) { return !!e.firstChild }, empty: function (e) { return !e.firstChild }, has: function (e, t, n) { return !!l(n[3], e).length }, header: function (e) { return /h\d/i.test(e.nodeName) }, text: function (e) { var t = e.getAttribute("type"), n = e.type; return "text" === n && (t === n || t === null) }, radio: function (e) { return "radio" === e.type }, checkbox: function (e) { return "checkbox" === e.type }, file: function (e) { return "file" === e.type }, password: function (e) { return "password" === e.type }, submit: function (e) { return "submit" === e.type }, image: function (e) { return "image" === e.type }, reset: function (e) { return "reset" === e.type }, button: function (e) { return "button" === e.type || e.nodeName.toLowerCase() === "button" }, input: function (e) { return /input|select|textarea|button/i.test(e.nodeName) } }, setFilters: { first: function (e, t) { return t === 0 }, last: function (e, t, n, r) { return t === r.length - 1 }, even: function (e, t) { return t % 2 === 0 }, odd: function (e, t) { return t % 2 === 1 }, lt: function (e, t, n) { return t < n[3] - 0 }, gt: function (e, t, n) { return t > n[3] - 0 }, nth: function (e, t, n) { return n[3] - 0 === t }, eq: function (e, t, n) { return n[3] - 0 === t } }, filter: { PSEUDO: function (e, t, n, r) { var i = t[1], s = c.filters[i]; if (s) return s(e, n, t, r); if (i === "contains") return (e.textContent || e.innerText || l.getText([e]) || "").indexOf(t[3]) >= 0; if (i === "not") { var o = t[3]; for (var u = 0, a = o.length; u < a; u++) if (o[u] === e) return !1; return !0 } l.error(i) }, CHILD: function (e, t) { var n = t[1], r = e; switch (n) { case "only": case "first": while (r = r.previousSibling) if (r.nodeType === 1) return !1; if (n === "first") return !0; r = e; case "last": while (r = r.nextSibling) if (r.nodeType === 1) return !1; return !0; case "nth": var i = t[2], s = t[3]; if (i === 1 && s === 0) return !0; var o = t[0], u = e.parentNode; if (u && (u.sizcache !== o || !e.nodeIndex)) { var a = 0; for (r = u.firstChild; r; r = r.nextSibling) r.nodeType === 1 && (r.nodeIndex = ++a); u.sizcache = o } var f = e.nodeIndex - s; return i === 0 ? f === 0 : f % i === 0 && f / i >= 0 } }, ID: function (e, t) { return e.nodeType === 1 && e.getAttribute("id") === t }, TAG: function (e, t) { return t === "*" && e.nodeType === 1 || e.nodeName.toLowerCase() === t }, CLASS: function (e, t) { return (" " + (e.className || e.getAttribute("class")) + " ").indexOf(t) > -1 }, ATTR: function (e, t) { var n = t[1], r = c.attrHandle[n] ? c.attrHandle[n](e) : e[n] != null ? e[n] : e.getAttribute(n), i = r + "", s = t[2], o = t[4]; return r == null ? s === "!=" : s === "=" ? i === o : s === "*=" ? i.indexOf(o) >= 0 : s === "~=" ? (" " + i + " ").indexOf(o) >= 0 : o ? s === "!=" ? i !== o : s === "^=" ? i.indexOf(o) === 0 : s === "$=" ? i.substr(i.length - o.length) === o : s === "|=" ? i === o || i.substr(0, o.length + 1) === o + "-" : !1 : i && r !== !1 }, POS: function (e, t, n, r) { var i = t[2], s = c.setFilters[i]; if (s) return s(e, n, t, r) } } }, h = c.match.POS, p = function (e, t) { return "\\" + (t - 0 + 1) }; for (var d in c.match) c.match[d] = new RegExp(c.match[d].source + /(?![^\[]*\])(?![^\(]*\))/.source), c.leftMatch[d] = new RegExp(/(^(?:.|\r|\n)*?)/.source + c.match[d].source.replace(/\\(\d+)/g, p)); var v = function (e, t) { e = Array.prototype.slice.call(e, 0); if (t) { t.push.apply(t, e); return t } return e }; try { Array.prototype.slice.call(L.documentElement.childNodes, 0)[0].nodeType } catch (m) { v = function (e, t) { var n = 0, r = t || []; if (s.call(e) === "[object Array]") Array.prototype.push.apply(r, e); else if (typeof e.length === "number") for (var i = e.length; n < i; n++) r.push(e[n]); else for (; e[n]; n++) r.push(e[n]); return r } } var g, y; L.documentElement.compareDocumentPosition ? g = function (e, t) { if (e === t) { o = !0; return 0 } if (!e.compareDocumentPosition || !t.compareDocumentPosition) return e.compareDocumentPosition ? -1 : 1; return e.compareDocumentPosition(t) & 4 ? -1 : 1 } : (g = function (e, t) { var n, r, i = [], s = [], u = e.parentNode, a = t.parentNode, f = u; if (e === t) { o = !0; return 0 } if (u === a) return y(e, t); if (!u) return -1; if (!a) return 1; while (f) i.unshift(f), f = f.parentNode; f = a; while (f) s.unshift(f), f = f.parentNode; n = i.length, r = s.length; for (var l = 0; l < n && l < r; l++) if (i[l] !== s[l]) return y(i[l], s[l]); return l === n ? y(e, s[l], -1) : y(i[l], t, 1) }, y = function (e, t, n) { if (e === t) return n; var r = e.nextSibling; while (r) { if (r === t) return -1; r = r.nextSibling } return 1 }), l.getText = function (e) { var t = "", n; for (var r = 0; e[r]; r++) n = e[r], n.nodeType === 3 || n.nodeType === 4 ? t += n.nodeValue : n.nodeType !== 8 && (t += l.getText(n.childNodes)); return t }, function () { var e = L.createElement("div"), n = "script" + (new Date).getTime(), r = L.documentElement; e.innerHTML = "<a name='" + n + "'/>", r.insertBefore(e, r.firstChild), L.getElementById(n) && (c.find.ID = function (e, n, r) { if (typeof n.getElementById !== "undefined" && !r) { var i = n.getElementById(e[1]); return i ? i.id === e[1] || typeof i.getAttributeNode !== "undefined" && i.getAttributeNode("id").nodeValue === e[1] ? [i] : t : [] } }, c.filter.ID = function (e, t) { var n = typeof e.getAttributeNode !== "undefined" && e.getAttributeNode("id"); return e.nodeType === 1 && n && n.nodeValue === t }), r.removeChild(e), r = e = null }(), function () { var e = L.createElement("div"); e.appendChild(L.createComment("")), e.getElementsByTagName("*").length > 0 && (c.find.TAG = function (e, t) { var n = t.getElementsByTagName(e[1]); if (e[1] === "*") { var r = []; for (var i = 0; n[i]; i++) n[i].nodeType === 1 && r.push(n[i]); n = r } return n }), e.innerHTML = "<a href='#'></a>", e.firstChild && typeof e.firstChild.getAttribute !== "undefined" && e.firstChild.getAttribute("href") !== "#" && (c.attrHandle.href = function (e) { return e.getAttribute("href", 2) }), e = null }(), L.querySelectorAll && function () { var e = l, t = L.createElement("div"), n = "__sizzle__"; t.innerHTML = "<p class='TEST'></p>"; if (!t.querySelectorAll || t.querySelectorAll(".TEST").length !== 0) { l = function (t, r, i, s) { r = r || L; if (!s && !l.isXML(r)) { var o = /^(\w+$)|^\.([\w\-]+$)|^#([\w\-]+$)/.exec(t); if (o && (r.nodeType === 1 || r.nodeType === 9)) { if (o[1]) return v(r.getElementsByTagName(t), i); if (o[2] && c.find.CLASS && r.getElementsByClassName) return v(r.getElementsByClassName(o[2]), i) } if (r.nodeType === 9) { if (t === "body" && r.body) return v([r.body], i); if (o && o[3]) { var u = r.getElementById(o[3]); if (!u || !u.parentNode) return v([], i); if (u.id === o[3]) return v([u], i) } try { return v(r.querySelectorAll(t), i) } catch (a) { } } else if (r.nodeType === 1 && r.nodeName.toLowerCase() !== "object") { var f = r, h = r.getAttribute("id"), p = h || n, d = r.parentNode, m = /^\s*[+~]/.test(t); h ? p = p.replace(/'/g, "\\$&") : r.setAttribute("id", p), m && d && (r = r.parentNode); try { if (!m || d) return v(r.querySelectorAll("[id='" + p + "'] " + t), i) } catch (g) { } finally { h || f.removeAttribute("id") } } } return e(t, r, i, s) }; for (var r in e) l[r] = e[r]; t = null } }(), function () { var e = L.documentElement, t = e.matchesSelector || e.mozMatchesSelector || e.webkitMatchesSelector || e.msMatchesSelector; if (t) { var n = !t.call(L.createElement("div"), "div"), r = !1; try { t.call(L.documentElement, "[test!='']:sizzle") } catch (i) { r = !0 } l.matchesSelector = function (e, i) { i = i.replace(/\=\s*([^'"\]]*)\s*\]/g, "='$1']"); if (!l.isXML(e)) try { if (r || !c.match.PSEUDO.test(i) && !/!=/.test(i)) { var s = t.call(e, i); if (s || !n || e.document && e.document.nodeType !== 11) return s } } catch (o) { } return l(i, null, null, [e]).length > 0 } } }(), function () { var e = L.createElement("div"); e.innerHTML = "<div class='test e'></div><div class='test'></div>"; if (e.getElementsByClassName && e.getElementsByClassName("e").length !== 0) { e.lastChild.className = "e"; if (e.getElementsByClassName("e").length === 1) return; c.order.splice(1, 0, "CLASS"), c.find.CLASS = function (e, t, n) { if (typeof t.getElementsByClassName !== "undefined" && !n) return t.getElementsByClassName(e[1]) }, e = null } }(), L.documentElement.contains ? l.contains = function (e, t) { return e !== t && (e.contains ? e.contains(t) : !0) } : L.documentElement.compareDocumentPosition ? l.contains = function (e, t) { return !!(e.compareDocumentPosition(t) & 16) } : l.contains = function () { return !1 }, l.isXML = function (e) { var t = (e ? e.ownerDocument || e : 0).documentElement; return t ? t.nodeName !== "HTML" : !1 }; var b = function (e, t) { var n, r = [], i = "", s = t.nodeType ? [t] : t; while (n = c.match.PSEUDO.exec(e)) i += n[0], e = e.replace(c.match.PSEUDO, ""); e = c.relative[e] ? e + "*" : e; for (var o = 0, u = s.length; o < u; o++) l(e, s[o], r); return l.filter(i, r) }; A.find = l, A.expr = l.selectors, A.expr[":"] = A.expr.filters, A.unique = l.uniqueSort, A.text = l.getText, A.isXMLDoc = l.isXML, A.contains = l.contains }(); var Z = /Until$/, et = /^(?:parents|prevUntil|prevAll)/, tt = /,/, nt = /^.[^:#\[\.,]*$/, rt = Array.prototype.slice, it = A.expr.match.POS, st = { children: !0, contents: !0, next: !0, prev: !0 }; A.fn.extend({ find: function (e) { var t = this.pushStack("", "find", e), n = 0; for (var r = 0, i = this.length; r < i; r++) { n = t.length, A.find(e, this[r], t); if (r > 0) for (var s = n; s < t.length; s++) for (var o = 0; o < n; o++) if (t[o] === t[s]) { t.splice(s--, 1); break } } return t }, has: function (e) { var t = A(e); return this.filter(function () { for (var e = 0, n = t.length; e < n; e++) if (A.contains(this, t[e])) return !0 }) }, not: function (e) { return this.pushStack(b(this, e, !1), "not", e) }, filter: function (e) { return this.pushStack(b(this, e, !0), "filter", e) }, is: function (e) { return !!e && A.filter(e, this).length > 0 }, closest: function (e, t) { var n = [], r, i, s = this[0]; if (A.isArray(e)) { var o, u, a = {}, f = 1; if (s && e.length) { for (r = 0, i = e.length; r < i; r++) u = e[r], a[u] || (a[u] = A.expr.match.POS.test(u) ? A(u, t || this.context) : u); while (s && s.ownerDocument && s !== t) { for (u in a) o = a[u], (o.jquery ? o.index(s) > -1 : A(s).is(o)) && n.push({ selector: u, elem: s, level: f }); s = s.parentNode, f++ } } return n } var l = it.test(e) ? A(e, t || this.context) : null; for (r = 0, i = this.length; r < i; r++) { s = this[r]; while (s) { if (l ? l.index(s) > -1 : A.find.matchesSelector(s, e)) { n.push(s); break } s = s.parentNode; if (!s || !s.ownerDocument || s === t) break } } n = n.length > 1 ? A.unique(n) : n; return this.pushStack(n, "closest", e) }, index: function (e) { if (!e || typeof e === "string") return A.inArray(this[0], e ? A(e) : this.parent().children()); return A.inArray(e.jquery ? e[0] : e, this) }, add: function (e, t) { var n = typeof e === "string" ? A(e, t) : A.makeArray(e), r = A.merge(this.get(), n); return this.pushStack(w(n[0]) || w(r[0]) ? r : A.unique(r)) }, andSelf: function () { return this.add(this.prevObject) } }), A.each({ parent: function (e) { var t = e.parentNode; return t && t.nodeType !== 11 ? t : null }, parents: function (e) { return A.dir(e, "parentNode") }, parentsUntil: function (e, t, n) { return A.dir(e, "parentNode", n) }, next: function (e) { return A.nth(e, 2, "nextSibling") }, prev: function (e) { return A.nth(e, 2, "previousSibling") }, nextAll: function (e) { return A.dir(e, "nextSibling") }, prevAll: function (e) { return A.dir(e, "previousSibling") }, nextUntil: function (e, t, n) { return A.dir(e, "nextSibling", n) }, prevUntil: function (e, t, n) { return A.dir(e, "previousSibling", n) }, siblings: function (e) { return A.sibling(e.parentNode.firstChild, e) }, children: function (e) { return A.sibling(e.firstChild) }, contents: function (e) { return A.nodeName(e, "iframe") ? e.contentDocument || e.contentWindow.document : A.makeArray(e.childNodes) } }, function (e, t) { A.fn[e] = function (n, r) { var i = A.map(this, t, n), s = rt.call(arguments); Z.test(e) || (r = n), r && typeof r === "string" && (i = A.filter(r, i)), i = this.length > 1 && !st[e] ? A.unique(i) : i, (this.length > 1 || tt.test(r)) && et.test(e) && (i = i.reverse()); return this.pushStack(i, e, s.join(",")) } }), A.extend({ filter: function (e, t, n) { n && (e = ":not(" + e + ")"); return t.length === 1 ? A.find.matchesSelector(t[0], e) ? [t[0]] : [] : A.find.matches(e, t) }, dir: function (e, n, r) { var i = [], s = e[n]; while (s && s.nodeType !== 9 && (r === t || s.nodeType !== 1 || !A(s).is(r))) s.nodeType === 1 && i.push(s), s = s[n]; return i }, nth: function (e, t, n, r) { t = t || 1; var i = 0; for (; e; e = e[n]) if (e.nodeType === 1 && ++i === t) break; return e }, sibling: function (e, t) { var n = []; for (; e; e = e.nextSibling) e.nodeType === 1 && e !== t && n.push(e); return n } }); var ot = / jQuery\d+="(?:\d+|null)"/g, ut = /^\s+/, at = /<(?!area|br|col|embed|hr|img|input|link|meta|param)(([\w:]+)[^>]*)\/>/ig, ft = /<([\w:]+)/, lt = /<tbody/i, ct = /<|&#?\w+;/, ht = /<(?:script|object|embed|option|style)/i, pt = /checked\s*(?:[^=]|=\s*.checked.)/i, dt = { option: [1, "<select multiple='multiple'>", "</select>"], legend: [1, "<fieldset>", "</fieldset>"], thead: [1, "<table>", "</table>"], tr: [2, "<table><tbody>", "</tbody></table>"], td: [3, "<table><tbody><tr>", "</tr></tbody></table>"], col: [2, "<table><tbody></tbody><colgroup>", "</colgroup></table>"], area: [1, "<map>", "</map>"], _default: [0, "", ""] }; dt.optgroup = dt.option, dt.tbody = dt.tfoot = dt.colgroup = dt.caption = dt.thead, dt.th = dt.td, A.support.htmlSerialize || (dt._default = [1, "div<div>", "</div>"]), A.fn.extend({ text: function (e) { if (A.isFunction(e)) return this.each(function (t) { var n = A(this); n.text(e.call(this, t, n.text())) }); if (typeof e !== "object" && e !== t) return this.empty().append((this[0] && this[0].ownerDocument || L).createTextNode(e)); return A.text(this) }, wrapAll: function (e) { if (A.isFunction(e)) return this.each(function (t) { A(this).wrapAll(e.call(this, t)) }); if (this[0]) { var t = A(e, this[0].ownerDocument).eq(0).clone(!0); this[0].parentNode && t.insertBefore(this[0]), t.map(function () { var e = this; while (e.firstChild && e.firstChild.nodeType === 1) e = e.firstChild; return e }).append(this) } return this }, wrapInner: function (e) { if (A.isFunction(e)) return this.each(function (t) { A(this).wrapInner(e.call(this, t)) }); return this.each(function () { var t = A(this), n = t.contents(); n.length ? n.wrapAll(e) : t.append(e) }) }, wrap: function (e) { return this.each(function () { A(this).wrapAll(e) }) }, unwrap: function () { return this.parent().each(function () { A.nodeName(this, "body") || A(this).replaceWith(this.childNodes) }).end() }, append: function () { return this.domManip(arguments, !0, function (e) { this.nodeType === 1 && this.appendChild(e) }) }, prepend: function () { return this.domManip(arguments, !0, function (e) { this.nodeType === 1 && this.insertBefore(e, this.firstChild) }) }, before: function () { if (this[0] && this[0].parentNode) return this.domManip(arguments, !1, function (e) { this.parentNode.insertBefore(e, this) }); if (arguments.length) { var e = A(arguments[0]); e.push.apply(e, this.toArray()); return this.pushStack(e, "before", arguments) } }, after: function () { if (this[0] && this[0].parentNode) return this.domManip(arguments, !1, function (e) { this.parentNode.insertBefore(e, this.nextSibling) }); if (arguments.length) { var e = this.pushStack(this, "after", arguments); e.push.apply(e, A(arguments[0]).toArray()); return e } }, remove: function (e, t) { for (var n = 0, r; (r = this[n]) != null; n++) if (!e || A.filter(e, [r]).length) !t && r.nodeType === 1 && (A.cleanData(r.getElementsByTagName("*")), A.cleanData([r])), r.parentNode && r.parentNode.removeChild(r); return this }, empty: function () { for (var e = 0, t; (t = this[e]) != null; e++) { t.nodeType === 1 && A.cleanData(t.getElementsByTagName("*")); while (t.firstChild) t.removeChild(t.firstChild) } return this }, clone: function (e, t) { e = e == null ? !1 : e, t = t == null ? e : t; return this.map(function () { return A.clone(this, e, t) }) }, html: function (e) { if (e === t) return this[0] && this[0].nodeType === 1 ? this[0].innerHTML.replace(ot, "") : null; if (typeof e !== "string" || ht.test(e) || !A.support.leadingWhitespace && ut.test(e) || dt[(ft.exec(e) || ["", ""])[1].toLowerCase()]) A.isFunction(e) ? this.each(function (t) { var n = A(this); n.html(e.call(this, t, n.html())) }) : this.empty().append(e); else { e = e.replace(at, "<$1></$2>"); try { for (var n = 0, r = this.length; n < r; n++) this[n].nodeType === 1 && (A.cleanData(this[n].getElementsByTagName("*")), this[n].innerHTML = e) } catch (i) { this.empty().append(e) } } return this }, replaceWith: function (e) { if (this[0] && this[0].parentNode) { if (A.isFunction(e)) return this.each(function (t) { var n = A(this), r = n.html(); n.replaceWith(e.call(this, t, r)) }); typeof e !== "string" && (e = A(e).detach()); return this.each(function () { var t = this.nextSibling, n = this.parentNode; A(this).remove(), t ? A(t).before(e) : A(n).append(e) }) } return this.length ? this.pushStack(A(A.isFunction(e) ? e() : e), "replaceWith", e) : this }, detach: function (e) { return this.remove(e, !0) }, domManip: function (e, n, r) { var i, s, o, u, a = e[0], f = []; if (!A.support.checkClone && arguments.length === 3 && typeof a === "string" && pt.test(a)) return this.each(function () { A(this).domManip(e, n, r, !0) }); if (A.isFunction(a)) return this.each(function (i) { var s = A(this); e[0] = a.call(this, i, n ? s.html() : t), s.domManip(e, n, r) }); if (this[0]) { u = a && a.parentNode, A.support.parentNode && u && u.nodeType === 11 && u.childNodes.length === this.length ? i = { fragment: u } : i = A.buildFragment(e, this, f), o = i.fragment, o.childNodes.length === 1 ? s = o = o.firstChild : s = o.firstChild; if (s) { n = n && A.nodeName(s, "tr"); for (var l = 0, c = this.length, h = c - 1; l < c; l++) r.call(n ? y(this[l], s) : this[l], i.cacheable || c > 1 && l < h ? A.clone(o, !0, !0) : o) } f.length && A.each(f, d) } return this } }), A.buildFragment = function (e, t, n) { var r, i, s, o = t && t[0] ? t[0].ownerDocument || t[0] : L; e.length === 1 && typeof e[0] === "string" && e[0].length < 512 && o === L && e[0].charAt(0) === "<" && !ht.test(e[0]) && (A.support.checkClone || !pt.test(e[0])) && (i = !0, s = A.fragments[e[0]], s && s !== 1 && (r = s)), r || (r = o.createDocumentFragment(), A.clean(e, o, r, n)), i && (A.fragments[e[0]] = s ? r : 1); return { fragment: r, cacheable: i } }, A.fragments = {}, A.each({ appendTo: "append", prependTo: "prepend", insertBefore: "before", insertAfter: "after", replaceAll: "replaceWith" }, function (e, t) { A.fn[e] = function (n) { var r = [], i = A(n), s = this.length === 1 && this[0].parentNode; if (s && s.nodeType === 11 && s.childNodes.length === 1 && i.length === 1) { i[t](this[0]); return this } for (var o = 0, u = i.length; o < u; o++) { var a = (o > 0 ? this.clone(!0) : this).get(); A(i[o])[t](a), r = r.concat(a) } return this.pushStack(r, e, i.selector) } }), A.extend({ clone: function (e, t, n) { var r = e.cloneNode(!0), i, s, o; if ((!A.support.noCloneEvent || !A.support.noCloneChecked) && (e.nodeType === 1 || e.nodeType === 11) && !A.isXMLDoc(e)) { m(e, r), i = v(e), s = v(r); for (o = 0; i[o]; ++o) m(i[o], s[o]) } if (t) { g(e, r); if (n) { i = v(e), s = v(r); for (o = 0; i[o]; ++o) g(i[o], s[o]) } } return r }, clean: function (e, t, n, r) { t = t || L, typeof t.createElement === "undefined" && (t = t.ownerDocument || t[0] && t[0].ownerDocument || L); var i = []; for (var s = 0, o; (o = e[s]) != null; s++) { typeof o === "number" && (o += ""); if (!o) continue; if (typeof o !== "string" || ct.test(o)) { if (typeof o === "string") { o = o.replace(at, "<$1></$2>"); var u = (ft.exec(o) || ["", ""])[1].toLowerCase(), a = dt[u] || dt._default, f = a[0], l = t.createElement("div"); l.innerHTML = a[1] + o + a[2]; while (f--) l = l.lastChild; if (!A.support.tbody) { var c = lt.test(o), h = u === "table" && !c ? l.firstChild && l.firstChild.childNodes : a[1] === "<table>" && !c ? l.childNodes : []; for (var p = h.length - 1; p >= 0; --p) A.nodeName(h[p], "tbody") && !h[p].childNodes.length && h[p].parentNode.removeChild(h[p]) } !A.support.leadingWhitespace && ut.test(o) && l.insertBefore(t.createTextNode(ut.exec(o)[0]), l.firstChild), o = l.childNodes } } else o = t.createTextNode(o); o.nodeType ? i.push(o) : i = A.merge(i, o) } if (n) for (s = 0; i[s]; s++) !r || !A.nodeName(i[s], "script") || i[s].type && i[s].type.toLowerCase() !== "text/javascript" ? (i[s].nodeType === 1 && i.splice.apply(i, [s + 1, 0].concat(A.makeArray(i[s].getElementsByTagName("script")))), n.appendChild(i[s])) : r.push(i[s].parentNode ? i[s].parentNode.removeChild(i[s]) : i[s]); return i }, cleanData: function (e) { var t, n, r = A.cache, i = A.expando, s = A.event.special, o = A.support.deleteExpando; for (var u = 0, a; (a = e[u]) != null; u++) { if (a.nodeName && A.noData[a.nodeName.toLowerCase()]) continue; n = a[A.expando]; if (n) { t = r[n] && r[n][i]; if (t && t.events) { for (var f in t.events) s[f] ? A.event.remove(a, f) : A.removeEvent(a, f, t.handle); t.handle && (t.handle.elem = null) } o ? delete a[A.expando] : a.removeAttribute && a.removeAttribute(A.expando), delete r[n] } } } }); var vt = /alpha\([^)]*\)/i, mt = /opacity=([^)]*)/, gt = /-([a-z])/ig, yt = /([A-Z]|^ms)/g, bt = /^-?\d+(?:px)?$/i, wt = /^-?\d/, Et = { position: "absolute", visibility: "hidden", display: "block" }, St = ["Left", "Right"], xt = ["Top", "Bottom"], Tt, Nt, Ct, kt = function (e, t) { return t.toUpperCase() }; A.fn.css = function (e, n) { if (arguments.length === 2 && n === t) return this; return A.access(this, e, n, !0, function (e, n, r) { return r !== t ? A.style(e, n, r) : A.css(e, n) }) }, A.extend({ cssHooks: { opacity: { get: function (e, t) { if (t) { var n = Tt(e, "opacity", "opacity"); return n === "" ? "1" : n } return e.style.opacity } } }, cssNumber: { zIndex: !0, fontWeight: !0, opacity: !0, zoom: !0, lineHeight: !0 }, cssProps: { "float": A.support.cssFloat ? "cssFloat" : "styleFloat" }, style: function (e, n, r, i) { if (e && e.nodeType !== 3 && e.nodeType !== 8 && e.style) { var s, o = A.camelCase(n), u = e.style, a = A.cssHooks[o]; n = A.cssProps[o] || o; if (r === t) { if (a && "get" in a && (s = a.get(e, !1, i)) !== t) return s; return u[n] } if (typeof r === "number" && isNaN(r) || r == null) return; typeof r === "number" && !A.cssNumber[o] && (r += "px"); if (!a || !("set" in a) || (r = a.set(e, r)) !== t) try { u[n] = r } catch (f) { } } }, css: function (e, n, r) { var i, s = A.camelCase(n), o = A.cssHooks[s]; n = A.cssProps[s] || s; if (o && "get" in o && (i = o.get(e, !0, r)) !== t) return i; if (Tt) return Tt(e, n, s) }, swap: function (e, t, n) { var r = {}; for (var i in t) r[i] = e.style[i], e.style[i] = t[i]; n.call(e); for (i in t) e.style[i] = r[i] }, camelCase: function (e) { return e.replace(gt, kt) } }), A.curCSS = A.css, A.each(["height", "width"], function (e, t) { A.cssHooks[t] = { get: function (e, n, r) { var i; if (n) { e.offsetWidth !== 0 ? i = p(e, t, r) : A.swap(e, Et, function () { i = p(e, t, r) }); if (i <= 0) { i = Tt(e, t, t), i === "0px" && Ct && (i = Ct(e, t, t)); if (i != null) return i === "" || i === "auto" ? "0px" : i } if (i < 0 || i == null) { i = e.style[t]; return i === "" || i === "auto" ? "0px" : i } return typeof i === "string" ? i : i + "px" } }, set: function (e, t) { if (!bt.test(t)) return t; t = parseFloat(t); if (t >= 0) return t + "px" } } }), A.support.opacity || (A.cssHooks.opacity = { get: function (e, t) { return mt.test((t && e.currentStyle ? e.currentStyle.filter : e.style.filter) || "") ? parseFloat(RegExp.$1) / 100 + "" : t ? "1" : "" }, set: function (e, t) { var n = e.style; n.zoom = 1; var r = A.isNaN(t) ? "" : "alpha(opacity=" + t * 100 + ")", i = n.filter || ""; n.filter = vt.test(i) ? i.replace(vt, r) : n.filter + " " + r } }), A(function () { A.support.reliableMarginRight || (A.cssHooks.marginRight = { get: function (e, t) { var n; A.swap(e, { display: "inline-block" }, function () { t ? n = Tt(e, "margin-right", "marginRight") : n = e.style.marginRight }); return n } }) }), L.defaultView && L.defaultView.getComputedStyle && (Nt = function (e, n, r) { var i, s, o; r = r.replace(yt, "-$1").toLowerCase(); if (!(s = e.ownerDocument.defaultView)) return t; if (o = s.getComputedStyle(e, null)) i = o.getPropertyValue(r), i === "" && !A.contains(e.ownerDocument.documentElement, e) && (i = A.style(e, r)); return i }), L.documentElement.currentStyle && (Ct = function (e, t) { var n, r = e.currentStyle && e.currentStyle[t], i = e.runtimeStyle && e.runtimeStyle[t], s = e.style; !bt.test(r) && wt.test(r) && (n = s.left, i && (e.runtimeStyle.left = e.currentStyle.left), s.left = t === "fontSize" ? "1em" : r || 0, r = s.pixelLeft + "px", s.left = n, i && (e.runtimeStyle.left = i)); return r === "" ? "auto" : r }), Tt = Nt || Ct, A.expr && A.expr.filters && (A.expr.filters.hidden = function (e) { var t = e.offsetWidth, n = e.offsetHeight; return t === 0 && n === 0 || !A.support.reliableHiddenOffsets && (e.style.display || A.css(e, "display")) === "none" }, A.expr.filters.visible = function (e) { return !A.expr.filters.hidden(e) }); var Lt = /%20/g, At = /\[\]$/, Ot = /\r?\n/g, Mt = /#.*$/, _t = /^(.*?):[ \t]*([^\r\n]*)\r?$/mg, Dt = /^(?:color|date|datetime|email|hidden|month|number|password|range|search|tel|text|time|url|week)$/i, Pt = /^(?:about|app|app\-storage|.+\-extension|file|widget):$/, Ht = /^(?:GET|HEAD)$/, Bt = /^\/\//, jt = /\?/, Ft = /<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi, It = /^(?:select|textarea)/i, qt = /\s+/, Rt = /([?&])_=[^&]*/, Ut = /(^|\-)([a-z])/g, zt = function (e, t, n) { return t + n.toUpperCase() }, Wt = /^([\w\+\.\-]+:)(?:\/\/([^\/?#:]*)(?::(\d+))?)?/, Xt = A.fn.load, Vt = {}, $t = {}, Jt, Kt; try { Jt = L.location.href } catch (Qt) { Jt = L.createElement("a"), Jt.href = "", Jt = Jt.href } Kt = Wt.exec(Jt.toLowerCase()) || [], A.fn.extend({ load: function (e, n, r) { if (typeof e !== "string" && Xt) return Xt.apply(this, arguments); if (!this.length) return this; var i = e.indexOf(" "); if (i >= 0) { var s = e.slice(i, e.length); e = e.slice(0, i) } var o = "GET"; n && (A.isFunction(n) ? (r = n, n = t) : typeof n === "object" && (n = A.param(n, A.ajaxSettings.traditional), o = "POST")); var u = this; A.ajax({ url: e, type: o, dataType: "html", data: n, complete: function (e, t, n) { n = e.responseText, e.isResolved() && (e.done(function (e) { n = e }), u.html(s ? A("<div>").append(n.replace(Ft, "")).find(s) : n)), r && u.each(r, [n, t, e]) } }); return this }, serialize: function () { return A.param(this.serializeArray()) }, serializeArray: function () { return this.map(function () { return this.elements ? A.makeArray(this.elements) : this }).filter(function () { return this.name && !this.disabled && (this.checked || It.test(this.nodeName) || Dt.test(this.type)) }).map(function (e, t) { var n = A(this).val(); return n == null ? null : A.isArray(n) ? A.map(n, function (e, n) { return { name: t.name, value: e.replace(Ot, "\r\n") } }) : { name: t.name, value: n.replace(Ot, "\r\n") } }).get() } }), A.each("ajaxStart ajaxStop ajaxComplete ajaxError ajaxSuccess ajaxSend".split(" "), function (e, t) { A.fn[t] = function (e) { return this.bind(t, e) } }), A.each(["get", "post"], function (e, n) { A[n] = function (e, r, i, s) { A.isFunction(r) && (s = s || i, i = r, r = t); return A.ajax({ type: n, url: e, data: r, success: i, dataType: s }) } }), A.extend({ getScript: function (e, n) { return A.get(e, t, n, "script") }, getJSON: function (e, t, n) { return A.get(e, t, n, "json") }, ajaxSetup: function (e, t) { t ? A.extend(!0, e, A.ajaxSettings, t) : (t = e, e = A.extend(!0, A.ajaxSettings, t)); for (var n in { context: 1, url: 1 }) n in t ? e[n] = t[n] : n in A.ajaxSettings && (e[n] = A.ajaxSettings[n]); return e }, ajaxSettings: { url: Jt, isLocal: Pt.test(Kt[1]), global: !0, type: "GET", contentType: "application/x-www-form-urlencoded", processData: !0, async: !0, accepts: { xml: "application/xml, text/xml", html: "text/html", text: "text/plain", json: "application/json, text/javascript", "*": "*/*" }, contents: { xml: /xml/, html: /html/, json: /json/ }, responseFields: { xml: "responseXML", text: "responseText" }, converters: { "* text": e.String, "text html": !0, "text json": A.parseJSON, "text xml": A.parseXML } }, ajaxPrefilter: h(Vt), ajaxTransport: h($t), ajax: function (e, n) { function r(e, n, r, c) { if (w !== 2) { w = 2, y && clearTimeout(y), g = t, v = c || "", x.readyState = e ? 4 : 0; var d, m, b, S = r ? f(i, x, r) : t, T, N; if (e >= 200 && e < 300 || e === 304) { if (i.ifModified) { if (T = x.getResponseHeader("Last-Modified")) A.lastModified[p] = T; if (N = x.getResponseHeader("Etag")) A.etag[p] = N } if (e === 304) n = "notmodified", d = !0; else try { m = a(i, S), n = "success", d = !0 } catch (C) { n = "parsererror", b = C } } else { b = n; if (!n || e) n = "error", e < 0 && (e = 0) } x.status = e, x.statusText = n, d ? u.resolveWith(s, [m, n, x]) : u.rejectWith(s, [x, n, b]), x.statusCode(h), h = t, E && o.trigger("ajax" + (d ? "Success" : "Error"), [x, i, d ? m : b]), l.resolveWith(s, [x, n]), E && (o.trigger("ajaxComplete", [x, i]), --A.active || A.event.trigger("ajaxStop")) } } typeof e === "object" && (n = e, e = t), n = n || {}; var i = A.ajaxSetup({}, n), s = i.context || i, o = s !== i && (s.nodeType || s instanceof A) ? A(s) : A.event, u = A.Deferred(), l = A._Deferred(), h = i.statusCode || {}, p, d = {}, v, m, g, y, b, w = 0, E, S, x = { readyState: 0, setRequestHeader: function (e, t) { w || (d[e.toLowerCase().replace(Ut, zt)] = t); return this }, getAllResponseHeaders: function () { return w === 2 ? v : null }, getResponseHeader: function (e) { var n; if (w === 2) { if (!m) { m = {}; while (n = _t.exec(v)) m[n[1].toLowerCase()] = n[2] } n = m[e.toLowerCase()] } return n === t ? null : n }, overrideMimeType: function (e) { w || (i.mimeType = e); return this }, abort: function (e) { e = e || "abort", g && g.abort(e), r(0, e); return this } }; u.promise(x), x.success = x.done, x.error = x.fail, x.complete = l.done, x.statusCode = function (e) { if (e) { var t; if (w < 2) for (t in e) h[t] = [h[t], e[t]]; else t = e[x.status], x.then(t, t) } return this }, i.url = ((e || i.url) + "").replace(Mt, "").replace(Bt, Kt[1] + "//"), i.dataTypes = A.trim(i.dataType || "*").toLowerCase().split(qt), i.crossDomain == null && (b = Wt.exec(i.url.toLowerCase()), i.crossDomain = b && (b[1] != Kt[1] || b[2] != Kt[2] || (b[3] || (b[1] === "http:" ? 80 : 443)) != (Kt[3] || (Kt[1] === "http:" ? 80 : 443)))), i.data && i.processData && typeof i.data !== "string" && (i.data = A.param(i.data, i.traditional)), c(Vt, i, n, x); if (w === 2) return !1; E = i.global, i.type = i.type.toUpperCase(), i.hasContent = !Ht.test(i.type), E && A.active++ === 0 && A.event.trigger("ajaxStart"); if (!i.hasContent) { i.data && (i.url += (jt.test(i.url) ? "&" : "?") + i.data), p = i.url; if (i.cache === !1) { var T = A.now(), N = i.url.replace(Rt, "$1_=" + T); i.url = N + (N === i.url ? (jt.test(i.url) ? "&" : "?") + "_=" + T : "") } } if (i.data && i.hasContent && i.contentType !== !1 || n.contentType) d["Content-Type"] = i.contentType; i.ifModified && (p = p || i.url, A.lastModified[p] && (d["If-Modified-Since"] = A.lastModified[p]), A.etag[p] && (d["If-None-Match"] = A.etag[p])), d.Accept = i.dataTypes[0] && i.accepts[i.dataTypes[0]] ? i.accepts[i.dataTypes[0]] + (i.dataTypes[0] !== "*" ? ", */*; q=0.01" : "") : i.accepts["*"]; for (S in i.headers) x.setRequestHeader(S, i.headers[S]); if (i.beforeSend && (i.beforeSend.call(s, x, i) === !1 || w === 2)) { x.abort(); return !1 } for (S in { success: 1, error: 1, complete: 1 }) x[S](i[S]); g = c($t, i, n, x); if (g) { x.readyState = 1, E && o.trigger("ajaxSend", [x, i]), i.async && i.timeout > 0 && (y = setTimeout(function () { x.abort("timeout") }, i.timeout)); try { w = 1, g.send(d, r) } catch (C) { status < 2 ? r(-1, C) : A.error(C) } } else r(-1, "No Transport"); return x }, param: function (e, n) { var r = [], i = function (e, t) { t = A.isFunction(t) ? t() : t, r[r.length] = encodeURIComponent(e) + "=" + encodeURIComponent(t) }; n === t && (n = A.ajaxSettings.traditional); if (A.isArray(e) || e.jquery && !A.isPlainObject(e)) A.each(e, function () { i(this.name, this.value) }); else for (var s in e) l(s, e[s], n, i); return r.join("&").replace(Lt, "+") } }), A.extend({ active: 0, lastModified: {}, etag: {} }); var Gt = A.now(), Yt = /(\=)\?(&|$)|\?\?/i; A.ajaxSetup({ jsonp: "callback", jsonpCallback: function () { return A.expando + "_" + Gt++ } }), A.ajaxPrefilter("json jsonp", function (t, n, r) { var i = typeof t.data === "string"; if (t.dataTypes[0] === "jsonp" || n.jsonpCallback || n.jsonp != null || t.jsonp !== !1 && (Yt.test(t.url) || i && Yt.test(t.data))) { var s, o = t.jsonpCallback = A.isFunction(t.jsonpCallback) ? t.jsonpCallback() : t.jsonpCallback, u = e[o], a = t.url, f = t.data, l = "$1" + o + "$2", c = function () { e[o] = u, s && A.isFunction(u) && e[o](s[0]) }; t.jsonp !== !1 && (a = a.replace(Yt, l), t.url === a && (i && (f = f.replace(Yt, l)), t.data === f && (a += (/\?/.test(a) ? "&" : "?") + t.jsonp + "=" + o))), t.url = a, t.data = f, e[o] = function (e) { s = [e] }, r.then(c, c), t.converters["script json"] = function () { s || A.error(o + " was not called"); return s[0] }, t.dataTypes[0] = "json"; return "script" } }), A.ajaxSetup({ accepts: { script: "text/javascript, application/javascript, application/ecmascript, application/x-ecmascript" }, contents: { script: /javascript|ecmascript/ }, converters: { "text script": function (e) { A.globalEval(e); return e } } }), A.ajaxPrefilter("script", function (e) { e.cache === t && (e.cache = !1), e.crossDomain && (e.type = "GET", e.global = !1) }), A.ajaxTransport("script", function (e) { if (e.crossDomain) { var n, r = L.head || L.getElementsByTagName("head")[0] || L.documentElement; return { send: function (i, s) { n = L.createElement("script"), n.async = "async", e.scriptCharset && (n.charset = e.scriptCharset), n.src = e.url, n.onload = n.onreadystatechange = function (e, i) { if (!n.readyState || /loaded|complete/.test(n.readyState)) n.onload = n.onreadystatechange = null, r && n.parentNode && r.removeChild(n), n = t, i || s(200, "success") }, r.insertBefore(n, r.firstChild) }, abort: function () { n && n.onload(0, 1) } } } }); var Zt = A.now(), en, tn; A.ajaxSettings.xhr = e.ActiveXObject ? function () { return !this.isLocal && o() || s() } : o, tn = A.ajaxSettings.xhr(), A.support.ajax = !!tn, A.support.cors = tn && "withCredentials" in tn, tn = t, A.support.ajax && A.ajaxTransport(function (e) { if (!e.crossDomain || A.support.cors) { var n; return { send: function (r, i) { var s = e.xhr(), o, a; e.username ? s.open(e.type, e.url, e.async, e.username, e.password) : s.open(e.type, e.url, e.async); if (e.xhrFields) for (a in e.xhrFields) s[a] = e.xhrFields[a]; e.mimeType && s.overrideMimeType && s.overrideMimeType(e.mimeType), !e.crossDomain && !r["X-Requested-With"] && (r["X-Requested-With"] = "XMLHttpRequest"); try { for (a in r) s.setRequestHeader(a, r[a]) } catch (f) { } s.send(e.hasContent && e.data || null), n = function (r, u) { var a, f, l, c, h; try { if (n && (u || s.readyState === 4)) { n = t, o && (s.onreadystatechange = A.noop, delete en[o]); if (u) s.readyState !== 4 && s.abort(); else { a = s.status, l = s.getAllResponseHeaders(), c = {}, h = s.responseXML, h && h.documentElement && (c.xml = h), c.text = s.responseText; try { f = s.statusText } catch (p) { f = "" } a || !e.isLocal || e.crossDomain ? a === 1223 && (a = 204) : a = c.text ? 200 : 404 } } } catch (d) { u || i(-1, d) } c && i(a, f, c, l) }, e.async && s.readyState !== 4 ? (en || (en = {}, u()), o = Zt++, s.onreadystatechange = en[o] = n) : n() }, abort: function () { n && n(0, 1) } } } }); var nn = {}, rn = /^(?:toggle|show|hide)$/, sn = /^([+\-]=)?([\d+.\-]+)([a-z%]*)$/i, on, un = [["height", "marginTop", "marginBottom", "paddingTop", "paddingBottom"], ["width", "marginLeft", "marginRight", "paddingLeft", "paddingRight"], ["opacity"]]; A.fn.extend({ show: function (e, t, n) { var s, o; if (e || e === 0) return this.animate(i("show", 3), e, t, n); for (var u = 0, a = this.length; u < a; u++) s = this[u], o = s.style.display, !A._data(s, "olddisplay") && o === "none" && (o = s.style.display = ""), o === "" && A.css(s, "display") === "none" && A._data(s, "olddisplay", r(s.nodeName)); for (u = 0; u < a; u++) { s = this[u], o = s.style.display; if (o === "" || o === "none") s.style.display = A._data(s, "olddisplay") || "" } return this }, hide: function (e, t, n) { if (e || e === 0) return this.animate(i("hide", 3), e, t, n); for (var r = 0, s = this.length; r < s; r++) { var o = A.css(this[r], "display"); o !== "none" && !A._data(this[r], "olddisplay") && A._data(this[r], "olddisplay", o) } for (r = 0; r < s; r++) this[r].style.display = "none"; return this }, _toggle: A.fn.toggle, toggle: function (e, t, n) { var r = typeof e === "boolean"; A.isFunction(e) && A.isFunction(t) ? this._toggle.apply(this, arguments) : e == null || r ? this.each(function () { var t = r ? e : A(this).is(":hidden"); A(this)[t ? "show" : "hide"]() }) : this.animate(i("toggle", 3), e, t, n); return this }, fadeTo: function (e, t, n, r) { return this.filter(":hidden").css("opacity", 0).show().end().animate({ opacity: t }, e, n, r) }, animate: function (e, t, n, i) { var s = A.speed(t, n, i); if (A.isEmptyObject(e)) return this.each(s.complete); return this[s.queue === !1 ? "each" : "queue"](function () { var t = A.extend({}, s), n, i = this.nodeType === 1, o = i && A(this).is(":hidden"), u = this; for (n in e) { var a = A.camelCase(n); n !== a && (e[a] = e[n], delete e[n], n = a); if (e[n] === "hide" && o || e[n] === "show" && !o) return t.complete.call(this); if (i && (n === "height" || n === "width")) { t.overflow = [this.style.overflow, this.style.overflowX, this.style.overflowY]; if (A.css(this, "display") === "inline" && A.css(this, "float") === "none") if (A.support.inlineBlockNeedsLayout) { var f = r(this.nodeName); f === "inline" ? this.style.display = "inline-block" : (this.style.display = "inline", this.style.zoom = 1) } else this.style.display = "inline-block" } A.isArray(e[n]) && ((t.specialEasing = t.specialEasing || {})[n] = e[n][1], e[n] = e[n][0]) } t.overflow != null && (this.style.overflow = "hidden"), t.curAnim = A.extend({}, e), A.each(e, function (n, r) { var i = new A.fx(u, t, n); if (rn.test(r)) i[r === "toggle" ? o ? "show" : "hide" : r](e); else { var s = sn.exec(r), a = i.cur(); if (s) { var f = parseFloat(s[2]), l = s[3] || (A.cssNumber[n] ? "" : "px"); l !== "px" && (A.style(u, n, (f || 1) + l), a = (f || 1) / i.cur() * a, A.style(u, n, a + l)), s[1] && (f = (s[1] === "-=" ? -1 : 1) * f + a), i.custom(a, f, l) } else i.custom(a, r, "") } }); return !0 }) }, stop: function (e, t) { var n = A.timers; e && this.queue([]), this.each(function () { for (var e = n.length - 1; e >= 0; e--) n[e].elem === this && (t && n[e](!0), n.splice(e, 1)) }), t || this.dequeue(); return this } }), A.each({ slideDown: i("show", 1), slideUp: i("hide", 1), slideToggle: i("toggle", 1), fadeIn: { opacity: "show" }, fadeOut: { opacity: "hide" }, fadeToggle: { opacity: "toggle" } }, function (e, t) { A.fn[e] = function (e, n, r) { return this.animate(t, e, n, r) } }), A.extend({ speed: function (e, t, n) { var r = e && typeof e === "object" ? A.extend({}, e) : { complete: n || !n && t || A.isFunction(e) && e, duration: e, easing: n && t || t && !A.isFunction(t) && t }; r.duration = A.fx.off ? 0 : typeof r.duration === "number" ? r.duration : r.duration in A.fx.speeds ? A.fx.speeds[r.duration] : A.fx.speeds._default, r.old = r.complete, r.complete = function () { r.queue !== !1 && A(this).dequeue(), A.isFunction(r.old) && r.old.call(this) }; return r }, easing: { linear: function (e, t, n, r) { return n + r * e }, swing: function (e, t, n, r) { return (-Math.cos(e * Math.PI) / 2 + .5) * r + n } }, timers: [], fx: function (e, t, n) { this.options = t, this.elem = e, this.prop = n, t.orig || (t.orig = {}) } }), A.fx.prototype = { update: function () { this.options.step && this.options.step.call(this.elem, this.now, this), (A.fx.step[this.prop] || A.fx.step._default)(this) }, cur: function () { if (this.elem[this.prop] != null && (!this.elem.style || this.elem.style[this.prop] == null)) return this.elem[this.prop]; var e, t = A.css(this.elem, this.prop); return isNaN(e = parseFloat(t)) ? !t || t === "auto" ? 0 : t : e }, custom: function (e, t, n) { function r(e) { return i.step(e) } var i = this, s = A.fx; this.startTime = A.now(), this.start = e, this.end = t, this.unit = n || this.unit || (A.cssNumber[this.prop] ? "" : "px"), this.now = this.start, this.pos = this.state = 0, r.elem = this.elem, r() && A.timers.push(r) && !on && (on = setInterval(s.tick, s.interval)) }, show: function () { this.options.orig[this.prop] = A.style(this.elem, this.prop), this.options.show = !0, this.custom(this.prop === "width" || this.prop === "height" ? 1 : 0, this.cur()), A(this.elem).show() }, hide: function () { this.options.orig[this.prop] = A.style(this.elem, this.prop), this.options.hide = !0, this.custom(this.cur(), 0) }, step: function (e) { var t = A.now(), n = !0; if (e || t >= this.options.duration + this.startTime) { this.now = this.end, this.pos = this.state = 1, this.update(), this.options.curAnim[this.prop] = !0; for (var r in this.options.curAnim) this.options.curAnim[r] !== !0 && (n = !1); if (n) { if (this.options.overflow != null && !A.support.shrinkWrapBlocks) { var i = this.elem, s = this.options; A.each(["", "X", "Y"], function (e, t) { i.style["overflow" + t] = s.overflow[e] }) } this.options.hide && A(this.elem).hide(); if (this.options.hide || this.options.show) for (var o in this.options.curAnim) A.style(this.elem, o, this.options.orig[o]); this.options.complete.call(this.elem) } return !1 } var u = t - this.startTime; this.state = u / this.options.duration; var a = this.options.specialEasing && this.options.specialEasing[this.prop], f = this.options.easing || (A.easing.swing ? "swing" : "linear"); this.pos = A.easing[a || f](this.state, u, 0, 1, this.options.duration), this.now = this.start + (this.end - this.start) * this.pos, this.update(); return !0 } }, A.extend(A.fx, { tick: function () { var e = A.timers; for (var t = 0; t < e.length; t++) e[t]() || e.splice(t--, 1); e.length || A.fx.stop() }, interval: 13, stop: function () { clearInterval(on), on = null }, speeds: { slow: 600, fast: 200, _default: 400 }, step: { opacity: function (e) { A.style(e.elem, "opacity", e.now) }, _default: function (e) { e.elem.style && e.elem.style[e.prop] != null ? e.elem.style[e.prop] = (e.prop === "width" || e.prop === "height" ? Math.max(0, e.now) : e.now) + e.unit : e.elem[e.prop] = e.now } } }), A.expr && A.expr.filters && (A.expr.filters.animated = function (e) { return A.grep(A.timers, function (t) { return e === t.elem }).length }); var an = /^t(?:able|d|h)$/i, fn = /^(?:body|html)$/i; "getBoundingClientRect" in L.documentElement ? A.fn.offset = function (e) { var t = this[0], r; if (e) return this.each(function (t) { A.offset.setOffset(this, e, t) }); if (!t || !t.ownerDocument) return null; if (t === t.ownerDocument.body) return A.offset.bodyOffset(t); try { r = t.getBoundingClientRect() } catch (i) { } var s = t.ownerDocument, o = s.documentElement; if (!r || !A.contains(o, t)) return r ? { top: r.top, left: r.left } : { top: 0, left: 0 }; var u = s.body, a = n(s), f = o.clientTop || u.clientTop || 0, l = o.clientLeft || u.clientLeft || 0, c = a.pageYOffset || A.support.boxModel && o.scrollTop || u.scrollTop, h = a.pageXOffset || A.support.boxModel && o.scrollLeft || u.scrollLeft, p = r.top + c - f, d = r.left + h - l; return { top: p, left: d } } : A.fn.offset = function (e) { var t = this[0]; if (e) return this.each(function (t) { A.offset.setOffset(this, e, t) }); if (!t || !t.ownerDocument) return null; if (t === t.ownerDocument.body) return A.offset.bodyOffset(t); A.offset.initialize(); var n, r = t.offsetParent, i = t, s = t.ownerDocument, o = s.documentElement, u = s.body, a = s.defaultView, f = a ? a.getComputedStyle(t, null) : t.currentStyle, l = t.offsetTop, c = t.offsetLeft; while ((t = t.parentNode) && t !== u && t !== o) { if (A.offset.supportsFixedPosition && f.position === "fixed") break; n = a ? a.getComputedStyle(t, null) : t.currentStyle, l -= t.scrollTop, c -= t.scrollLeft, t === r && (l += t.offsetTop, c += t.offsetLeft, A.offset.doesNotAddBorder && (!A.offset.doesAddBorderForTableAndCells || !an.test(t.nodeName)) && (l += parseFloat(n.borderTopWidth) || 0, c += parseFloat(n.borderLeftWidth) || 0), i = r, r = t.offsetParent), A.offset.subtractsBorderForOverflowNotVisible && n.overflow !== "visible" && (l += parseFloat(n.borderTopWidth) || 0, c += parseFloat(n.borderLeftWidth) || 0), f = n } if (f.position === "relative" || f.position === "static") l += u.offsetTop, c += u.offsetLeft; A.offset.supportsFixedPosition && f.position === "fixed" && (l += Math.max(o.scrollTop, u.scrollTop), c += Math.max(o.scrollLeft, u.scrollLeft)); return { top: l, left: c } }, A.offset = { initialize: function () { var e = L.body, t = L.createElement("div"), n, r, i, s, o = parseFloat(A.css(e, "marginTop")) || 0, u = "<div style='position:absolute;top:0;left:0;margin:0;border:5px solid #000;padding:0;width:1px;height:1px;'><div></div></div><table style='position:absolute;top:0;left:0;margin:0;border:5px solid #000;padding:0;width:1px;height:1px;' cellpadding='0' cellspacing='0'><tr><td></td></tr></table>"; A.extend(t.style, { position: "absolute", top: 0, left: 0, margin: 0, border: 0, width: "1px", height: "1px", visibility: "hidden" }), t.innerHTML = u, e.insertBefore(t, e.firstChild), n = t.firstChild, r = n.firstChild, s = n.nextSibling.firstChild.firstChild, this.doesNotAddBorder = r.offsetTop !== 5, this.doesAddBorderForTableAndCells = s.offsetTop === 5, r.style.position = "fixed", r.style.top = "20px", this.supportsFixedPosition = r.offsetTop === 20 || r.offsetTop === 15, r.style.position = r.style.top = "", n.style.overflow = "hidden", n.style.position = "relative", this.subtractsBorderForOverflowNotVisible = r.offsetTop === -5, this.doesNotIncludeMarginInBodyOffset = e.offsetTop !== o, e.removeChild(t), A.offset.initialize = A.noop }, bodyOffset: function (e) { var t = e.offsetTop, n = e.offsetLeft; A.offset.initialize(), A.offset.doesNotIncludeMarginInBodyOffset && (t += parseFloat(A.css(e, "marginTop")) || 0, n += parseFloat(A.css(e, "marginLeft")) || 0); return { top: t, left: n } }, setOffset: function (e, t, n) { var r = A.css(e, "position"); r === "static" && (e.style.position = "relative"); var i = A(e), s = i.offset(), o = A.css(e, "top"), u = A.css(e, "left"), a = (r === "absolute" || r === "fixed") && A.inArray("auto", [o, u]) > -1, f = {}, l = {}, c, h; a && (l = i.position()), c = a ? l.top : parseInt(o, 10) || 0, h = a ? l.left : parseInt(u, 10) || 0, A.isFunction(t) && (t = t.call(e, n, s)), t.top != null && (f.top = t.top - s.top + c), t.left != null && (f.left = t.left - s.left + h), "using" in t ? t.using.call(e, f) : i.css(f) } }, A.fn.extend({ position: function () { if (!this[0]) return null; var e = this[0], t = this.offsetParent(), n = this.offset(), r = fn.test(t[0].nodeName) ? { top: 0, left: 0 } : t.offset(); n.top -= parseFloat(A.css(e, "marginTop")) || 0, n.left -= parseFloat(A.css(e, "marginLeft")) || 0, r.top += parseFloat(A.css(t[0], "borderTopWidth")) || 0, r.left += parseFloat(A.css(t[0], "borderLeftWidth")) || 0; return { top: n.top - r.top, left: n.left - r.left } }, offsetParent: function () { return this.map(function () { var e = this.offsetParent || L.body; while (e && !fn.test(e.nodeName) && A.css(e, "position") === "static") e = e.offsetParent; return e }) } }), A.each(["Left", "Top"], function (e, r) { var i = "scroll" + r; A.fn[i] = function (r) { var s = this[0], o; if (!s) return null; if (r !== t) return this.each(function () { o = n(this), o ? o.scrollTo(e ? A(o).scrollLeft() : r, e ? r : A(o).scrollTop()) : this[i] = r }); o = n(s); return o ? "pageXOffset" in o ? o[e ? "pageYOffset" : "pageXOffset"] : A.support.boxModel && o.document.documentElement[i] || o.document.body[i] : s[i] } }), A.each(["Height", "Width"], function (e, n) { var r = n.toLowerCase(); A.fn["inner" + n] = function () { return this[0] ? parseFloat(A.css(this[0], r, "padding")) : null }, A.fn["outer" + n] = function (e) { return this[0] ? parseFloat(A.css(this[0], r, e ? "margin" : "border")) : null }, A.fn[r] = function (e) { var i = this[0]; if (!i) return e == null ? null : this; if (A.isFunction(e)) return this.each(function (t) { var n = A(this); n[r](e.call(this, t, n[r]())) }); if (A.isWindow(i)) { var s = i.document.documentElement["client" + n]; return i.document.compatMode === "CSS1Compat" && s || i.document.body["client" + n] || s } if (i.nodeType === 9) return Math.max(i.documentElement["client" + n], i.body["scroll" + n], i.documentElement["scroll" + n], i.body["offset" + n], i.documentElement["offset" + n]); if (e === t) { var o = A.css(i, r), u = parseFloat(o); return A.isNaN(u) ? o : u } return this.css(r, typeof e === "string" ? e : e + "px") } }), e.jQuery = e.$ = A })(window); (function (e) { function a(e) { o.toggle(!!e) } function f() { i && o.scrollLeft(i.scrollLeft()) } function l() { s = i; i = null; r.each(function () { var n = e(this), r = n.offset().top, s = r + n.height(), o = t.scrollTop() + t.height(), u = 30; if (r + u < o && s > o) { i = n; return false } }); if (!i) { a(); return } var n = i.scrollLeft(), l = i.scrollLeft(90019001).scrollLeft(), c = i.innerWidth(), h = c + l; i.scrollLeft(n); if (h <= c) { a(); return } a(true); if (!s || s[0] !== i[0]) { s && s.unbind("scroll", f); i.scroll(f).after(o) } o.css({ left: i.offset().left - t.scrollLeft(), width: c }).scrollLeft(n); u.width(h) } var t = e(this), n = e("html"), r = e([]), i, s, o = e('<div id="floating-scrollbar"><div/></div>'), u = o.children(); o.hide().css({ position: "fixed", bottom: 0, height: "30px", overflowX: "auto", overflowY: "hidden" }).scroll(function () { i && i.scrollLeft(o.scrollLeft()) }); u.css({ border: "1px solid #fff", opacity: .01 }); e.fn.floatingScrollbar = function (e) { if (e === false) { r = r.not(this); this.unbind("scroll", f); if (!r.length) { o.detach(); t.unbind("resize scroll", l) } } else if (this.length) { if (!r.length) { t.resize(l).scroll(l) } r = r.add(this) } l(); return this }; e.floatingScrollbarUpdate = l })(jQuery); $(function () { $(".sh .highlight, .sample").floatingScrollbar() }); var row_list = []; var col_list = []; var divs = 13; $(document).keyup(function (e) { if (e.keyCode == 27) { document.getElementById("print_select").className = "hide_in_print hidden" } }); String.prototype.format = function () { var e = arguments; return this.replace(/{(\d+)}/g, function (t, n) { return typeof e[n] != "undefined" ? e[n] : "" }) }; var initListLink = function () { $("[id$=-list-link]").live("click", function () { var e = $(this); var t = e.attr("id").substring(0, e.attr("id").indexOf("-")); var n = e.closest("table"); var r = e.attr("status_text").split(";"); if (e.text() == r[0]) { n.find(".openable[id^=div_{0}]".format(t)).show(); n.find("[id^=check_{0}_]".format(t)).attr("checked", "checked"); e.text(r[1]) } else { n.find(".openable[id^=div_{0}]".format(t)).hide(); n.find("[id^=check_{0}_]".format(t)).removeAttr("checked"); e.text(r[0]) } }) }; var initShowRefLink = function () { $("[id=show-ref-link]").live("click", function () { var e = $(this); var t = e.attr("status_text").split(";"); $("#analysis_table td:nth-child(4),#analysis_table th:nth-child(4)").toggle(); if ($("#analysis_table td:nth-child(4),#analysis_table th:nth-child(4)").is(":visible")) { $("#analysis_table_container").css("width", "525px"); $("#analysis_table_container").css("margin-left", "500px"); e.html("<b>{0}</b>".format(t[1])) } else { $("#analysis_table_container").css("width", "698px"); $("#analysis_table_container").css("margin-left", "327px"); e.html("<b>{0}</b>".format(t[0])) } }) }; var initAnalyses = function () { $("#check_analysis_all_col").change(function () { if (this.checked) { $("#analysis_table tr:nth-child(1) td:nth-child(n+5) input").attr("checked", true); $("#analysis_table td:nth-child(n+5),#analysis_table th:nth-child(n+5)").addClass("show_col_in_print") } if (!this.checked) { $("#analysis_table tr:nth-child(1) td:nth-child(n+5) input").attr("checked", false); $("#analysis_table  td:nth-child(n+5),#analysis_table th:nth-child(n+5)").removeClass("show_col_in_print") } }); $("#check_analysis_all_row").change(function () { if (this.checked) { $("#analysis_table tr:nth-child(n+3) td:nth-child(1) input").attr("checked", true); $("#analysis_table tr").addClass("show_row_in_print") } if (!this.checked) { $("#analysis_table tr:nth-child(n+3) td:nth-child(1) input").attr("checked", false); $("#analysis_table tr").removeClass("show_row_in_print") } }) }; $(document).ready(function () { initListLink(); initShowRefLink(); $(window).scroll(function () { var e = $(window).scrollTop(); var t = $(window).scrollTop() + $(window).height() - 168; var n = $("#menu-list-container").offset(); var r = n.top; var i = n.top + $("#menu-list-container").height(); if ($("#menu-list-container").height() > $(window).height() - 168) { if (t > i) { $("#menu-list-container").css({ top: e - ($("#menu-list-container").height() - $(window).height()) - 168 + "px" }) } if (e < r) { $("#menu-list-container").css({ top: e + "px" }) } } else { $("#menu-list-container").css({ top: e + "px" }) } }); $("#analysis_table tr td input").attr("checked", true); $("#analysis_table tr th input").attr("checked", true); $("#analysis_table td,#analysis_table th").addClass("show_col_in_print"); $("#analysis_table tr").addClass("show_row_in_print"); $('input[type="checkbox"]').change(function () { var e = this.id.split("_"); if (e[1] == "uuring" || e[1] == "operatsioon" || e[1] == "radioloogiauuring" || e[1] == "radioloogiaulesvote" || e[1] == "patoloogiauuring") { $("[id=div_" + e[1] + "_" + e[2] + "]").toggle() } else if (e[1] == "analysis" && e[2] == "col") { if (this.checked) { $("#analysis_table td:nth-child(" + ($(this).closest("td").index() + 1) + "),#analysis_table th:nth-child(" + ($(this).closest("td").index() + 1) + ")").addClass("show_col_in_print") } if (!this.checked) { $("#analysis_table td:nth-child(" + ($(this).closest("td").index() + 1) + "),#analysis_table th:nth-child(" + ($(this).closest("td").index() + 1) + ")").removeClass("show_col_in_print") } } else if (e[1] == "analysis" && e[2] == "row") { if (this.checked) { $("#analysis_table tr:nth-child(2)").addClass("show_row_in_print"); $("#analysis_table tr:nth-child(" + ($(this).closest("tr").index() + 1) + ")").addClass("show_row_in_print") } if (!this.checked) { $("#analysis_table tr:nth-child(2)").addClass("show_row_in_print"); $("#analysis_table tr:nth-child(" + ($(this).closest("tr").index() + 1) + ")").removeClass("show_row_in_print") } } }); initAnalyses() }); $(function () { $("body").find(".print_menu_item").click(function () { printMenuItemSelect($(this)) }); $("body").find(".osakondadesviibimine_on_off_button").click(function () { var e = $("body").find("[id=div_osakondadesviibimine]"); if (e.is(":visible")) { e.hide() } else { e.show() } }); $(".sample").floatingScrollbar(); setTimeout(function () { $("#analysis_table").find("tr").each(function () { var e = $(this); var t = e.outerHeight(); if (e.index() < 2) { return true } e.find("td").each(function () { var e = $(this); if (e.index() < 4) { e.css({ "word-wrap": "break-word" }); e.css({ height: "auto" }) } else { return false } }); var t = e.outerHeight(); e.find("td").each(function () { var e = $(this); var n = parseInt(e.css("height").replace("px", "")) + parseInt(e.css("padding-bottom").replace("px", "")) + parseInt(e.css("padding-top").replace("px", "")); if (e.index() < 4) { if (t < n) { t = n } } else { return false } }); e.css({ height: t + "px" }); e.find("td").each(function () { var e = $(this); if (e.index() < 4) { e.css({ height: "inherit" }) } else { return false } }) }) }, 10) })
            ]]>
          </xsl:text>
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
          table.tableWholePage{border-collapse:collapse}
          .subHeader,.subHeader td{font-size:16px;vertical-align:middle;font-weight:700}
          .lighter_text{font-weight:lighter}
          .subHeader td{height:40px}
          .check-box-center tr:not(.trOpen) td:last-child,.check-box-center tr:not(.trOpen) th:last-child{text-align:center;width:90px}
          #wholeWrapper{width:100%;height:100%}
          #side_bar{position:fixed;top:0;left:0;height:100%;width:110px;background-image:url(data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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);text-align:center}
          ul li{text-align:center;margin-left:auto;margin-right:auto;width:110px;display:block;margin-top:10px}
          ul:first-child{padding-top:15px}
          ul li a,ul li a:visited{display:inline-block;color:#444e52;font-size:12px;font-weight:bolder;text-decoration:none;width:110px}
          ul li a span{display:block;vertical-align:bottom}
          ul li span{font-weight:bolder;font-size:12px}
          #menu-list-container{position:absolute;width:110px;top:0;padding-bottom:10px}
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
        </style>
        <style type="text/css" media="print">
          @page{size:auto}
          hr{width:1024px;margin:20px auto}
          .show_in_print{display:block}
          #divMain{position:absolute;height:100%;right:0;left:0;display:block!important;background-image:none}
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
          *,.tableWholePage tr.trOpen td,.openable{background-color:transparent}
          .show_cell_only_in_print,.show_col_in_print{display:table-cell!important}
          #side_bar,.hide_in_print,#analysis_table tr:nth-child(1){display:none!important}
          #analysis_table td:nth-child(2),#analysis_table th:nth-child(2),#analysis_table td:nth-child(3),#analysis_table th:nth-child(3){position:static}
          .show_row_in_print,.show_table_row_in_print{display:table-row!important}
        </style>
      </head>
      <body>
        <div id="wholeWrapper">
          <xsl:call-template name="Print"></xsl:call-template>
          <div id="divMain">
            <xsl:call-template name="PrintPäis"></xsl:call-template>
            <xsl:call-template name="Päis"></xsl:call-template>
            <xsl:call-template name="LõplikKliinilineDiagnoos"></xsl:call-template>
            <xsl:call-template name="Anamnees"></xsl:call-template>
            <xsl:call-template name="Ravimid"></xsl:call-template>
            <xsl:call-template name="Ravisoovitused"></xsl:call-template>
            <xsl:call-template name="Allergia"></xsl:call-template>
            <xsl:call-template name="UuringudJaProtseduurid"></xsl:call-template>
            <xsl:call-template name="Operatsioonid"></xsl:call-template>
            <xsl:call-template name="RadioloogiaUuringud"></xsl:call-template>
            <xsl:call-template name="PatoloogiaUuringud"></xsl:call-template>
            <xsl:choose>
              <xsl:when test="urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.1.1' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.1.2' or urn:templateId/@extension='1.3.6.1.4.1.28284.6.1.1.1.3'">
                <xsl:call-template name="AnalüüsidVana"></xsl:call-template>
              </xsl:when>
              <xsl:otherwise>
                <xsl:call-template name="Analüüsid"></xsl:call-template>
              </xsl:otherwise>
            </xsl:choose>
            <xsl:call-template name="Immuniseerimine"></xsl:call-template>
            <xsl:call-template name="Töökorraldus"></xsl:call-template>
            <xsl:call-template name="VäljastatudDokumendid"></xsl:call-template>
            <xsl:call-template name="TevislikuSeisundiKirjeldus"></xsl:call-template>
            <xsl:call-template name="Raviarst"></xsl:call-template>
            <xsl:call-template name="SuunatudEdasiRavile"></xsl:call-template>
            <xsl:call-template name="Perearst"></xsl:call-template>
            <xsl:call-template name="Patsient"></xsl:call-template>
            <xsl:call-template name="DokumendiAndmed"></xsl:call-template>
          </div>
        </div>
      </body>
    </html>
  </xsl:template>

  <xsl:template name="Print">
    <div id="side_bar"></div>
    <div>
      <div id="menu-list-container" class="hide_in_print">
        <ul id="menu">
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
            <li>
              <a href="#part_diagnoos">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6jGzhsAAAGsUlEQVR42tSZa2wUVRSA77x22wIt2y1QaAsqKaBBDKUgUKAUDI8IxJBCGkDQpFHRBLBijCRgVIKaaNEEg4g/KBFCgCAiRBGlFNqgUGkC0vDwSYhQaJfWwm5n5+U5dx6d3e4u7T5we9PTmbmZueebs+fec84dRtM00tsaH+sAhVOKRzOElBCGmQTHUdA1DM4z4MiBKETT2uD4N5jmEpyfhmM1XP9KDGPV153ssU4mGksDaBbDMC+CrGAIkw+Q8IeCI8LRdi8dHXSgGk3/B33aVTivAtlWX1vTnFBogM0EuA0IzLJsCsOwhGUBkmUNaFYHD8LWWVUKrakqUVWNXquq2oHgIO8AvCfu0OOnTl8OoJUA5oYjYTkE5ghrATOdVg4ydae1dVEpuEJUhYLjC7TAseLsqRM74wI9fkpxX7DkZwC3lEJyHOE4A9YObA7IMF3GsOswwXWLq0RREF7RX0JVd0H/S2dra+5GDQ3WHcBx7Hdg3QKO4wnHcwHWJUHA3W2Wb9usrsggioxWP6co6hyw+u0eQyMwz3N1AJzP8QAM0GhlNgbYcPAqiqJDKzIFvyrLSlE48JDQANxXEARYi5ixvNAJzMQJNhS8ZgOXJRl7GyRJmgbgXVyFDTWIw+HYbgHziQU25wEKnS+gD/Wifp2ja+sCPWFayXJ46zITmLP7cAIbhQY9qM8ERw7kiegecEOm0+n8AyMazwuWhbEtXVz62/y5s5ugP+zM9Xq93NEfjw/ctXf/8Fhekk5OcBVZltB32kRRfOTMyWpPyDCelpa6UZZVAOYDgAueGHP7+WVL1sHpMRA5nLL+GekpcF/JhYuNW89fbHRHC265ChhUlqQM5ILul7tAg5WzHA5nOV3WbD6Mb+3OdDXALftCKZg8Y5ahCXyNYe/Cs/smT5zwOljITWKApr5LwVWwuFIOfBvA2s0B0BnpGat9oijQddgANmd1a2vrjXAK6E9oThCMlPCS77/9Fka2e92FFP1+du+Bg4Ordu/JN4GptZEBeBRGFZAPutcHu0e5GekCLATQCiYLEfwvcOkipGjmrC0sx2/Rx4oMXPPtYeJ0OIRnyxbPqz5Zu+Pa9evplluZk5PjKJ8JTVePidNnjvaJHdlsiLBsBoAIi6wleoTDCSQTSfITv18kkhhZjIY/11dOp8Nj12UthcCFfMhpWXpY3tBFN27dorkEiXFpM0Mzg79AD8fyQ8PElQl0cMqFbjssb3Ap5uLU0gzLzAhl5SiIdYsbyZBqJkMRJPh5K+8OYW3gnGm5h+gXhycy4vXopYkWNmIipwV99543838HDih1Qi+DyGlBS37JQZIFOvzirXOa0OBJRnnHJCmvXhEhpwUNkUwjSW5oI+JqFnRKSorcG/Y7TE4K7XL19/YGaJOTQg9wu5tJsm80aQanCZ2TM+SyFlQ1JxUv3eAhJDcn55IF/djIEcdIsu/pAd+jI/N/sKDnzZ3z9YAsty+ZmZEPOe014p9PFo67nMzugXzIGVDYzp8753PIW9VQ4C2eOwMTDTax5Cmm2eNxB8cL5EEu5AtV2GZs+rDy/PGaU0Npimo8gPsQkI3JYoe4Eg4noC/uazpkcH2gAn9BEByreEEIqP4xY5xRPPXaurUVY+CyLbhyaVtWtvjTn87Wb/T6OgR72QPsPMux23HL2V6pxCfQmfkya8B2phNoNChqJeQygbvsewzNzd26ZFHpBXMlMbdvsdzBCh23FQSwBB9X0fc46A4AhWYDVgzkQa5IXwLay0oXvgnl/84zv5wbZN/5oZU5d5/SK5aEiGUCgNHKEwrHNSEPct1vW+z7tate2ZaXm9OOD9rBeWPbKu7CBe7Gol7UjxzI091d09QbN5u2Vqxbv6i5pSXtQS9xWW63t3LTu/sGZw9aCZe+bm1A4o3wwJrN7208kpczpP1BAqM+1Iv6QwF350tA/3/b2z/6YPMnT/9cr/t4YgNIQdMbr64+kt6v32vQ1RrVlwDTVUAqDhw6vKxq957hXp9PiDdwWmqqtGJJ2e8LF8z7Ei4rw1m4J9BmmwWRcc0XO3Y+Xl1bN0RRFDZWWIx0JVOK/il/bvkFd6br41CTLlZobP1AVsDkXLj/4KGHaupOZ8N5ahQTzVdcNOlm6TML/oLzA9BVFbysxRPaCvmYroDMbrx8ZWT9uQbXpStX02HFSfPcueP0dXTwMC5MAUZLhRIp0+USYWJ5R43IbyssGNsKqTAmP0dBvrFHukRD29vDIGMxLcegCpIN0sdYmVRj9/QmyDWQRpAGM1uLOhj1xg/6/wkwAMlsZvy4rOccAAAAAElFTkSuQmCC" />
                <span>Diagnoos</span>
              </a>
            </li>
          </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DRUG']">
            <li>
              <a href="#part_ravimid">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6jGzhsAAAGsUlEQVR42tSZa2wUVRSA77x22wIt2y1QaAsqKaBBDKUgUKAUDI8IxJBCGkDQpFHRBLBijCRgVIKaaNEEg4g/KBFCgCAiRBGlFNqgUGkC0vDwSYhQaJfWwm5n5+U5dx6d3e4u7T5we9PTmbmZueebs+fec84dRtM00tsaH+sAhVOKRzOElBCGmQTHUdA1DM4z4MiBKETT2uD4N5jmEpyfhmM1XP9KDGPV153ssU4mGksDaBbDMC+CrGAIkw+Q8IeCI8LRdi8dHXSgGk3/B33aVTivAtlWX1vTnFBogM0EuA0IzLJsCsOwhGUBkmUNaFYHD8LWWVUKrakqUVWNXquq2oHgIO8AvCfu0OOnTl8OoJUA5oYjYTkE5ghrATOdVg4ydae1dVEpuEJUhYLjC7TAseLsqRM74wI9fkpxX7DkZwC3lEJyHOE4A9YObA7IMF3GsOswwXWLq0RREF7RX0JVd0H/S2dra+5GDQ3WHcBx7Hdg3QKO4wnHcwHWJUHA3W2Wb9usrsggioxWP6co6hyw+u0eQyMwz3N1AJzP8QAM0GhlNgbYcPAqiqJDKzIFvyrLSlE48JDQANxXEARYi5ixvNAJzMQJNhS8ZgOXJRl7GyRJmgbgXVyFDTWIw+HYbgHziQU25wEKnS+gD/Wifp2ja+sCPWFayXJ46zITmLP7cAIbhQY9qM8ERw7kiegecEOm0+n8AyMazwuWhbEtXVz62/y5s5ugP+zM9Xq93NEfjw/ctXf/8Fhekk5OcBVZltB32kRRfOTMyWpPyDCelpa6UZZVAOYDgAueGHP7+WVL1sHpMRA5nLL+GekpcF/JhYuNW89fbHRHC265ChhUlqQM5ILul7tAg5WzHA5nOV3WbD6Mb+3OdDXALftCKZg8Y5ahCXyNYe/Cs/smT5zwOljITWKApr5LwVWwuFIOfBvA2s0B0BnpGat9oijQddgANmd1a2vrjXAK6E9oThCMlPCS77/9Fka2e92FFP1+du+Bg4Ordu/JN4GptZEBeBRGFZAPutcHu0e5GekCLATQCiYLEfwvcOkipGjmrC0sx2/Rx4oMXPPtYeJ0OIRnyxbPqz5Zu+Pa9evplluZk5PjKJ8JTVePidNnjvaJHdlsiLBsBoAIi6wleoTDCSQTSfITv18kkhhZjIY/11dOp8Nj12UthcCFfMhpWXpY3tBFN27dorkEiXFpM0Mzg79AD8fyQ8PElQl0cMqFbjssb3Ap5uLU0gzLzAhl5SiIdYsbyZBqJkMRJPh5K+8OYW3gnGm5h+gXhycy4vXopYkWNmIipwV99543838HDih1Qi+DyGlBS37JQZIFOvzirXOa0OBJRnnHJCmvXhEhpwUNkUwjSW5oI+JqFnRKSorcG/Y7TE4K7XL19/YGaJOTQg9wu5tJsm80aQanCZ2TM+SyFlQ1JxUv3eAhJDcn55IF/djIEcdIsu/pAd+jI/N/sKDnzZ3z9YAsty+ZmZEPOe014p9PFo67nMzugXzIGVDYzp8753PIW9VQ4C2eOwMTDTax5Cmm2eNxB8cL5EEu5AtV2GZs+rDy/PGaU0Npimo8gPsQkI3JYoe4Eg4noC/uazpkcH2gAn9BEByreEEIqP4xY5xRPPXaurUVY+CyLbhyaVtWtvjTn87Wb/T6OgR72QPsPMux23HL2V6pxCfQmfkya8B2phNoNChqJeQygbvsewzNzd26ZFHpBXMlMbdvsdzBCh23FQSwBB9X0fc46A4AhWYDVgzkQa5IXwLay0oXvgnl/84zv5wbZN/5oZU5d5/SK5aEiGUCgNHKEwrHNSEPct1vW+z7tate2ZaXm9OOD9rBeWPbKu7CBe7Gol7UjxzI091d09QbN5u2Vqxbv6i5pSXtQS9xWW63t3LTu/sGZw9aCZe+bm1A4o3wwJrN7208kpczpP1BAqM+1Iv6QwF350tA/3/b2z/6YPMnT/9cr/t4YgNIQdMbr64+kt6v32vQ1RrVlwDTVUAqDhw6vKxq957hXp9PiDdwWmqqtGJJ2e8LF8z7Ei4rw1m4J9BmmwWRcc0XO3Y+Xl1bN0RRFDZWWIx0JVOK/il/bvkFd6br41CTLlZobP1AVsDkXLj/4KGHaupOZ8N5ahQTzVdcNOlm6TML/oLzA9BVFbysxRPaCvmYroDMbrx8ZWT9uQbXpStX02HFSfPcueP0dXTwMC5MAUZLhRIp0+USYWJ5R43IbyssGNsKqTAmP0dBvrFHukRD29vDIGMxLcegCpIN0sdYmVRj9/QmyDWQRpAGM1uLOhj1xg/6/wkwAMlsZvy4rOccAAAAAElFTkSuQmCC" />
                <span>Ravimid</span>
              </a>
            </li>
          </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ALL']">
            <li>
              <a href="#part_allergiad">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" />
                <span>Allergiad</span>
              </a>
            </li>
          </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
            <li>
              <a href="#part_uuringud">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" />
                <span>Uuringud</span>
              </a>
            </li>
          </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
            <li>
              <a href="#part_operatsioonid">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" />
                <span>Operatsioonid</span>
              </a>
            </li>
           </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
            <li>
              <a href="#part_radioloogiauuringud">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" />
                <span>Radioloogilised uuringud</span>
              </a>
            </li>
          </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PAT_PROC']">
            <li>
              <a href="#part_patoloogiauuringud">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6jGzhsAAAGsUlEQVR42tSZa2wUVRSA77x22wIt2y1QaAsqKaBBDKUgUKAUDI8IxJBCGkDQpFHRBLBijCRgVIKaaNEEg4g/KBFCgCAiRBGlFNqgUGkC0vDwSYhQaJfWwm5n5+U5dx6d3e4u7T5we9PTmbmZueebs+fec84dRtM00tsaH+sAhVOKRzOElBCGmQTHUdA1DM4z4MiBKETT2uD4N5jmEpyfhmM1XP9KDGPV153ssU4mGksDaBbDMC+CrGAIkw+Q8IeCI8LRdi8dHXSgGk3/B33aVTivAtlWX1vTnFBogM0EuA0IzLJsCsOwhGUBkmUNaFYHD8LWWVUKrakqUVWNXquq2oHgIO8AvCfu0OOnTl8OoJUA5oYjYTkE5ghrATOdVg4ydae1dVEpuEJUhYLjC7TAseLsqRM74wI9fkpxX7DkZwC3lEJyHOE4A9YObA7IMF3GsOswwXWLq0RREF7RX0JVd0H/S2dra+5GDQ3WHcBx7Hdg3QKO4wnHcwHWJUHA3W2Wb9usrsggioxWP6co6hyw+u0eQyMwz3N1AJzP8QAM0GhlNgbYcPAqiqJDKzIFvyrLSlE48JDQANxXEARYi5ixvNAJzMQJNhS8ZgOXJRl7GyRJmgbgXVyFDTWIw+HYbgHziQU25wEKnS+gD/Wifp2ja+sCPWFayXJ46zITmLP7cAIbhQY9qM8ERw7kiegecEOm0+n8AyMazwuWhbEtXVz62/y5s5ugP+zM9Xq93NEfjw/ctXf/8Fhekk5OcBVZltB32kRRfOTMyWpPyDCelpa6UZZVAOYDgAueGHP7+WVL1sHpMRA5nLL+GekpcF/JhYuNW89fbHRHC265ChhUlqQM5ILul7tAg5WzHA5nOV3WbD6Mb+3OdDXALftCKZg8Y5ahCXyNYe/Cs/smT5zwOljITWKApr5LwVWwuFIOfBvA2s0B0BnpGat9oijQddgANmd1a2vrjXAK6E9oThCMlPCS77/9Fka2e92FFP1+du+Bg4Ordu/JN4GptZEBeBRGFZAPutcHu0e5GekCLATQCiYLEfwvcOkipGjmrC0sx2/Rx4oMXPPtYeJ0OIRnyxbPqz5Zu+Pa9evplluZk5PjKJ8JTVePidNnjvaJHdlsiLBsBoAIi6wleoTDCSQTSfITv18kkhhZjIY/11dOp8Nj12UthcCFfMhpWXpY3tBFN27dorkEiXFpM0Mzg79AD8fyQ8PElQl0cMqFbjssb3Ap5uLU0gzLzAhl5SiIdYsbyZBqJkMRJPh5K+8OYW3gnGm5h+gXhycy4vXopYkWNmIipwV99543838HDih1Qi+DyGlBS37JQZIFOvzirXOa0OBJRnnHJCmvXhEhpwUNkUwjSW5oI+JqFnRKSorcG/Y7TE4K7XL19/YGaJOTQg9wu5tJsm80aQanCZ2TM+SyFlQ1JxUv3eAhJDcn55IF/djIEcdIsu/pAd+jI/N/sKDnzZ3z9YAsty+ZmZEPOe014p9PFo67nMzugXzIGVDYzp8753PIW9VQ4C2eOwMTDTax5Cmm2eNxB8cL5EEu5AtV2GZs+rDy/PGaU0Npimo8gPsQkI3JYoe4Eg4noC/uazpkcH2gAn9BEByreEEIqP4xY5xRPPXaurUVY+CyLbhyaVtWtvjTn87Wb/T6OgR72QPsPMux23HL2V6pxCfQmfkya8B2phNoNChqJeQygbvsewzNzd26ZFHpBXMlMbdvsdzBCh23FQSwBB9X0fc46A4AhWYDVgzkQa5IXwLay0oXvgnl/84zv5wbZN/5oZU5d5/SK5aEiGUCgNHKEwrHNSEPct1vW+z7tate2ZaXm9OOD9rBeWPbKu7CBe7Gol7UjxzI091d09QbN5u2Vqxbv6i5pSXtQS9xWW63t3LTu/sGZw9aCZe+bm1A4o3wwJrN7208kpczpP1BAqM+1Iv6QwF350tA/3/b2z/6YPMnT/9cr/t4YgNIQdMbr64+kt6v32vQ1RrVlwDTVUAqDhw6vKxq957hXp9PiDdwWmqqtGJJ2e8LF8z7Ei4rw1m4J9BmmwWRcc0XO3Y+Xl1bN0RRFDZWWIx0JVOK/il/bvkFd6br41CTLlZobP1AVsDkXLj/4KGHaupOZ8N5ahQTzVdcNOlm6TML/oLzA9BVFbysxRPaCvmYroDMbrx8ZWT9uQbXpStX02HFSfPcueP0dXTwMC5MAUZLhRIp0+USYWJ5R43IbyssGNsKqTAmP0dBvrFHukRD29vDIGMxLcegCpIN0sdYmVRj9/QmyDWQRpAGM1uLOhj1xg/6/wkwAMlsZvy4rOccAAAAAElFTkSuQmCC" />
                <span>Patoloogia uuringud</span>
              </a>
            </li>
          </xsl:if>
          <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
            <li>
              <a href="#part_analyysid">
                <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" />
                <span>Analüüsid</span>
              </a>
            </li>
          </xsl:if>
        </ul>
      </div>
      <div id="footerDiv" class="hide_in_print">
        <img class="pointer_image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi" onclick="show_print_options()"/>
			  <span style="clear: both;display: block;font-size: 12px; font-weight: bold;margin-top: 10px; margin-bottom: 10px;">Print</span>
        <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADEAAAAwCAYAAAC4wJK5AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5NDE0ODVDNTYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5NDE0ODVDNDYzMDUxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="logo" />
        <span style="clear: both;display: block;font-size: 12px; font-weight: bold;margin-top: 10px;">E-TERVIS</span>
      </div>
    </div>
    <div id="print_select" class="hide_in_print hidden" style="background-color: #0094bb;">
      <p style="text-align:right;">
        <a href="javascript:show_print_options()" style="color: #ffffff; text-decoration:none;">X</a>
      </p>
      <table id="print_table">
        <tr>
          <th>Milliseid andmeid soovid printida:</th>
        </tr>
        <tr>
          <td>
            <input type="checkbox" class="regular-checkbox print_menu_item print_menu_item_all" id="print_all" value="All" checked=""/>
            <label for="print_all" class="nonselectable"></label> Kõik
          </td>
        </tr>
        <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DRUG']">
          <tr>
            <td>
              <input type="checkbox" class="regular-checkbox print_menu_item" block="block_ravimid" id="print_rav" value="All"/>
              <label for="print_rav" class="nonselectable"></label> Ravimid
            </td>
          </tr>
        </xsl:if>
        <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
          <tr>
            <td>
              <input type="checkbox" class="regular-checkbox print_menu_item" block="block_protseduurid" id="print_prc" value="All"/>
              <label for="print_prc" class="nonselectable"></label> Uuringud ja protseduurid
            </td>
          </tr>
        </xsl:if>
        <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
          <tr>
            <td>
              <input type="checkbox" class="regular-checkbox print_menu_item" block="block_operatsioonid" id="print_ope" value="All"/>
              <label for="print_ope" class="nonselectable"></label> Operatsioonid
            </td>
          </tr>
        </xsl:if>
        <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']">
          <tr>
            <td>
              <input type="checkbox" class="regular-checkbox print_menu_item" block="block_analüüsid" id="print_ana" value="All"/>
              <label for="print_ana" class="nonselectable"></label> Analüüsid
            </td>
          </tr>
        </xsl:if>
        <tr>
          <td>
            <img class="pointer_image" src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo4RjZBMkNEMURDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo4RjZBMkNEMERDQTExMUUyODVDNUM5NzFDQzE1QzEwRiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6NDYzQkM0QjUzRTIwNjgxMTgwODNBNjg4RTQ3RDA1ODAiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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" alt="prindi" onclick="printpage()"/>
          </td>
        </tr>
      </table>
    </div>
  </xsl:template>

  <xsl:template name="PrintPäis">
    <div id="label_print_all" class="tdTableBlock div_show_only_in_print">
      <p>
        <b>Digiloo haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Statsionaarne epikriis nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
      </p>
      <hr/>
    </div>
    <div id="label_print_part" class="tdTableBlock hidden hide_in_print">
      <p>
        <b>Digiloo haigusjuhtumi nr <xsl:value-of select="urn:setId/@extension"/>.</b> Väljavõte statsionaarsest epikriisist nr <xsl:value-of select="urn:id/@extension"/> versioon <xsl:value-of select="urn:versionNumber/@value"/>.
      </p>
      <hr/>
    </div>
  </xsl:template>

  <xsl:template name="Päis">
    <xsl:variable name="encompassing" select="urn:componentOf/urn:encompassingEncounter"/>
    <xsl:variable name="entity" select="$encompassing/urn:encounterParticipant/urn:assignedEntity"/>
    <xsl:variable name="encounter" select="$encompassing/ext:encounter"/>
    <xsl:variable name="patientRole" select="urn:recordTarget/urn:patientRole"/>
    <div class="tdTableBlock">
      <table class="tableRight">
        <xsl:for-each select="urn:author/urn:assignedAuthor/urn:representedOrganization/urn:name">
          <tr>
            <td>
              <b>Viibis ravil: </b><span><xsl:value-of select="."/></span>
            </td>
          </tr>
        </xsl:for-each>
        <tr>
          <td class="hide_in_print">
            <b>
              <a id="osakondadesviibimine-list-link" class="osakondadesviibimine_on_off_button" status_text="Kuva osakondades viibimine;Peida osakondades viibimine" style="cursor:pointer;text-decoration:underline;">Kuva osakondades viibimine</a>
            </b>
            <br/>
          </td>
        </tr>
        <xsl:for-each select="$encounter/ext:priorityCode">
          <tr>
            <td>
              <b>Pöördumise erakorralisus: </b><span><xsl:value-of select="@displayName"/></span>
            </td>
          </tr>
        </xsl:for-each>
        <xsl:for-each select="$encounter/ext:admissionReferralSourceCode">
          <tr class="show_table_row_in_print">
            <td>
              <b>Saabumise viis: </b><span><xsl:value-of select="@displayName"/></span>
            </td>
          </tr>
        </xsl:for-each>
        <xsl:for-each select="$entity/urn:assignedPerson/urn:name">
          <tr>
            <td>
              <b>Suunaja: </b>
              <span>
                <xsl:call-template name="Nimi">
                  <xsl:with-param name="nimi" select="."/>
                </xsl:call-template>
                <xsl:for-each select="$entity/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
                  <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
                </xsl:for-each>
              </span>
            </td>
          </tr>
        </xsl:for-each>
        <xsl:for-each select="$entity/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
          <tr>
            <td>
              <b>Eriala: </b><span><xsl:value-of select="@extension"/><xsl:text> - </xsl:text><xsl:value-of select="@assigningAuthorityName"/></span>
            </td>
          </tr>
        </xsl:for-each>
        <xsl:for-each select="$entity/urn:representedOrganization/urn:name">
          <tr class="show_table_row_in_print">
            <td>
              <b>Tervishoiuasutus: </b>
              <span>
                <xsl:value-of select="."/>
                <xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
                  <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
                </xsl:for-each>
              </span>
            </td>
          </tr>
        </xsl:for-each>
        <xsl:for-each select="urn:inFulfillmentOf/urn:order/urn:id">
          <tr class="show_table_row_in_print">
            <td>
              <b>Saatekirja number: </b><span><xsl:value-of select="@extension"/></span>
            </td>
          </tr>
        </xsl:for-each>
      </table>
      <h1>
        <xsl:call-template name="Nimi">
          <xsl:with-param name="nimi" select="$patientRole/urn:patient/urn:name"/>
        </xsl:call-template>
      </h1>
      <h2 class="spanCode"><xsl:value-of select="$patientRole/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]/@extension"/></h2>
      <xsl:for-each select="$encompassing/urn:effectiveTime">
        <h2>
          Algus: 
          <span class="spanDate">
            <xsl:call-template name="Kuupäev">
              <xsl:with-param name="kuupäev" select="urn:low/@value"/>
            </xsl:call-template>
          </span> ja lõpp: 
          <span class="spanDate">
            <xsl:call-template name="Kuupäev">
              <xsl:with-param name="kuupäev" select="urn:high/@value"/>
            </xsl:call-template>
          </span>
        </h2>
      </xsl:for-each>
      <xsl:for-each select="urn:componentOf/urn:encompassingEncounter/urn:dischargeDispositionCode">
        <p class="text_content div_show_only_in_print">
          <b>Haiglast lahkumise viis: </b> <xsl:value-of select="@displayName"/>
        </p>
      </xsl:for-each>
      <a id="show-all-hidden-link" class="floatedToRight hide_in_print" href="javascript:show_all_hidden_data()"><b status_text="Näita kõiki andmed;Tagasi lühivaatesse">Näita kõiki andmed</b></a>
      <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DEATH']/urn:entry/urn:act[urn:code/@code='DEATHDOC']">
        <hr class="hide_in_print"/>
        <table id="tableSurm">
          <tr>
            <td>
              <b>SURM</b>
            </td>
            <xsl:for-each select="urn:entryRelationship/urn:act[urn:code/@code='DEATH']/urn:effectiveTime">
              <td>
                <b>Surma aeg: </b>
                <xsl:call-template name="Kuupäev">
                  <xsl:with-param name="kuupäev" select="@value"/>
                </xsl:call-template>
              </td>
            </xsl:for-each>
            <xsl:for-each select="urn:reference/urn:externalDocument/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
              <td>
                <b>Teatise nr: </b> <xsl:value-of select="@extension"/>
              </td>
            </xsl:for-each>
            <xsl:for-each select="urn:effectiveTime">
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
      <br/>
      <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HOSP']/urn:entry/urn:encounter[urn:code/@code='STAT']">
        <div id="div_osakondadesviibimine" class="div_show_only_in_print">
          <table class="tableWholePage">
            <tr>
              <th style="padding:8px">Kliinik</th>
              <th style="padding:8px">Osakond</th>
              <th style="padding:8px">Voodiprofiil</th>
              <th style="padding:8px">Saabus</th>
              <th style="padding:8px">Lahkus</th>
              <th style="padding:8px">Voodipäevi</th>
            </tr>
            <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HOSP']/urn:entry/urn:encounter[urn:code/@code='STAT']">
              <tr>
                <td><xsl:value-of select="urn:performer/urn:assignedEntity/urn:representedOrganization/urn:asOrganizationPartOf/urn:wholeOrganization/urn:name"/></td>
                <td><xsl:value-of select="urn:performer/urn:assignedEntity/urn:representedOrganization/urn:name"/></td>
                <td><xsl:value-of select="urn:performer/urn:assignedEntity/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.15')]/@extension"/></td>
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
                <td><xsl:value-of select="ext:encounter/ext:lengthOfStayQuantity/@value"/></td>
              </tr>
            </xsl:for-each>
          </table>
        </div>
      </xsl:if>
    </div>
  </xsl:template>

  <xsl:template name="LõplikKliinilineDiagnoos">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DGN']">
      <div id="div[1]" class="tdTableBlock selectable">
        <a id="part_diagnoos" class="bookmarklink"></a>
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
                <td><xsl:value-of select="urn:originalText"/></td>
                <td><b><xsl:value-of select="@code"/> - </b><span><xsl:value-of select="@displayName"/></span></td>
                <td class="centerAlign"><b><xsl:value-of select="urn:qualifier/urn:value/@displayName"/></b></td>
              </tr>
            </xsl:for-each>
          </xsl:if>
          <xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']">
            <tr class="subHeader">
              <td colspan="3">Põhihaiguse tüsistused</td>
            </tr>
            <xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='MAIN_COMPL']/urn:value">
              <tr>
                <td><xsl:value-of select="urn:originalText"/></td>
                <td><b><xsl:value-of select="@code"/> - </b><span><xsl:value-of select="@displayName"/></span></td>
                <td class="boldText centerAlign"></td>
              </tr>
            </xsl:for-each>
          </xsl:if>
          <xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']">
            <tr class="subHeader">
              <td colspan="3">Kaasuvad haigused</td>
            </tr>
            <xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='BY_ILLNESS']/urn:value">
              <tr>
                <td><xsl:value-of select="urn:originalText"/></td>
                <td><b><xsl:value-of select="@code"/> - </b><span><xsl:value-of select="@displayName"/></span></td>
                <td class="centerAlign"><b><xsl:value-of select="urn:qualifier/urn:value/@displayName"/></b></td>
              </tr>
            </xsl:for-each>
          </xsl:if>
          <xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']">
            <tr class="subHeader">
              <td colspan="3">Välispõhjus</td>
            </tr>
            <xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='OUTER']/urn:value">
              <tr id="row_valispohjused">
                <td></td>
                <td><b><xsl:value-of select="@code"/> - </b><span><xsl:value-of select="@displayName"/></span></td>
                <td></td>
              </tr>
            </xsl:for-each>
          </xsl:if>
        </table>
        <xsl:if test="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
          <table class="tableWholePage" id="diagnoos">
            <tr class="subHeader">
              <td colspan="6">Pahaloomulise kasvaja levik</td>
            </tr>
            <tr>
              <th>Paikmed</th>
              <th>Kliinilne TNM</th>
              <th>Kliinilne staadium</th>
              <th>Patoloogiline TNM</th>
              <th>Patoloogiline staadium</th>
              <th>Diferentseerumisaste</th>
            </tr>
            <xsl:for-each select="urn:entry/urn:observation[urn:interpretationCode/@code='TNM']">
              <tr>
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.44.')]/@displayName"/></td>
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/@code"/></td>
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.70.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.75.')]/@displayName"/></td>
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/@code"/></td>
                <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.71.')]/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.76.')]/@displayName"/></td>
                <td class="middleAligned"><xsl:value-of select="urn:value[@codeSystem='1.3.6.1.4.1.28284.6.2.1.42.1']/@code"/></td>
              </tr>
            </xsl:for-each>
          </table>
        </xsl:if>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Anamnees">
    <xsl:variable name="anamnees" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANAM']/urn:text"/>
    <xsl:variable name="ravikokkuvõte" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUM']"/>
    <div id="div[2]" class="tdTableBlock selectable">
      <a id="part_anamnees" class="bookmarklink"></a>
			<hr/>
      <xsl:for-each select="$anamnees">
          <h4 class="subHeader">Anamnees</h4>
          <xsl:for-each select="urn:paragraph/urn:content">
            <p class="text_content"><xsl:copy-of select="node()"/></p>
          </xsl:for-each>
        <xsl:for-each select="urn:list/urn:item[@ID='ANA']/urn:content">
          <p class="text_content"><xsl:copy-of select="node()"/></p>
        </xsl:for-each>
         <h4 class="subHeader">Haiguse kulg/ravikokkuvõte</h4>
        <xsl:for-each select="urn:list/urn:item[@ID='CASE']/urn:content">
          <p class="text_content"><xsl:copy-of select="node()"/></p>
        </xsl:for-each>
      </xsl:for-each>
      <xsl:for-each select="$ravikokkuvõte">
	      <xsl:for-each select="urn:text/urn:paragraph[@ID='SUMSUM']/urn:content">
          <p class="text_content"><xsl:copy-of select="node()"/></p>
        </xsl:for-each>
	      <xsl:for-each select="urn:text/urn:list/urn:item[@ID='DRUG']/urn:content">
          <p class="text_content div_show_only_in_print">Ravimid - <xsl:copy-of select="node()"/></p>
        </xsl:for-each>
	      <xsl:for-each select="urn:text/urn:list/urn:item[@ID='PRC']/urn:content">
          <p class="text_content div_show_only_in_print">Protseduurid - <xsl:copy-of select="node()"/></p>
        </xsl:for-each>
      </xsl:for-each>
      <xsl:for-each select="$anamnees/urn:list/urn:item[@ID='DGN']/urn:content">
        <p class="text_content"><xsl:copy-of select="node()"/></p>
      </xsl:for-each>
    </div>
  </xsl:template>

  <xsl:template name="Ravimid">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DRUG']">
      <div id="div[3]" class="tdTableBlock selectable block_ravimid">
        <a id="part_ravimid" class="bookmarklink"></a>
        <hr/>
        <h2 class="no-bottom-margin">Ravimid</h2>
        <table class="tableWholePage">
          <xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='CURE']">
            <xsl:if test="position()=1">
              <tr class="subHeader">
                <td colspan="3">Ravimid haiglas</td>
              </tr>
              <tr class="rowTitle">
                <th>Toimeaine</th>
                <th>Ühekordne annus</th>
                <th>Manustamiskordi</th>
              </tr>
            </xsl:if>
            <tr>
              <td>
                <xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
                  <xsl:value-of select="@code"/><xsl:text> </xsl:text><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
              <td>
                <xsl:for-each select="urn:doseQuantity">
                  <xsl:value-of select="@value"/><xsl:text> </xsl:text><xsl:value-of select="@unit"/>
                </xsl:for-each>
              </td>
              <td>
                <xsl:for-each select="urn:rateQuantity">
                  <xsl:value-of select="@value"/><xsl:text> x </xsl:text><xsl:value-of select="@unit"/>
                </xsl:for-each>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:entry/urn:substanceAdministration[urn:code/@code='PRE']">
            <xsl:if test="position()=1">
              <tr class="subHeader">
                <td  colspan="3">Väljakirjutatud ravimid</td>
              </tr>
              <tr class="rowTitle">
                <th>Toimeaine</th>
                <th>Ühekordne annus</th>
                <th>Manustamiskordi</th>
              </tr>
            </xsl:if>
            <tr>
              <td>
                <xsl:for-each select="urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:code">
                  <xsl:value-of select="@code"/><xsl:text> </xsl:text><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
              <td>
                <xsl:for-each select="urn:doseQuantity">
                  <xsl:value-of select="@value"/><xsl:text> </xsl:text><xsl:value-of select="@unit"/>
                </xsl:for-each>
              </td>
              <td>
                <xsl:for-each select="urn:rateQuantity">
                  <xsl:value-of select="@value"/><xsl:text> x </xsl:text><xsl:value-of select="@unit"/>
                </xsl:for-each>
              </td>
            </tr>
          </xsl:for-each>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Ravisoovitused">
    <xsl:if test="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR'] or urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='REGIME']">
      <div id="div[4]" class="tdTableBlock selectable">
        <hr/>
        <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DIR']">
          <table class="tableRight" style="min-width:220px;max-width:300px;">
            <xsl:for-each select="urn:entry/urn:encounter/urn:effectiveTime">
              <tr>
                <td>
                  <b>Tagasikutsumine: </b>
                  <span class="blueColor">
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
                  <b><xsl:value-of select="."/></b>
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
                  <p><xsl:value-of select="."/></p>
                </xsl:for-each>
              </xsl:for-each>
            </td>
          </tr>
        </table>
      </div>
    </xsl:if>
  </xsl:template>

  <xsl:template name="Allergia">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ALL']">
      <div id="div[5]" class="tdTableBlock selectable">
        <a id="part_allergiad" class="bookmarklink"></a>
        <hr/>
        <h2>Allergia</h2>
        <table class="tableWholePage">
          <tr class="rowTitle">
            <th>Kuupäev</th>
            <th>Materjal / Ravim</th>
            <th>Diagnoos</th>
            <th>Kliiniline diagnoos</th>
          </tr>
          <xsl:for-each select="urn:entry/urn:observation">
            <tr>
              <td>
                <xsl:call-template name="Kuupäev">
                  <xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
                </xsl:call-template>
              </td>
              <td><xsl:value-of select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:name"/></td>
              <td><xsl:value-of select="urn:value/@code"/><xsl:text> - </xsl:text><xsl:value-of select="urn:value/@displayName"/></td>
              <td><xsl:value-of select="urn:value/urn:originalText"/></td>
            </tr>
          </xsl:for-each>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="UuringudJaProtseduurid">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='PROC']">
      <xsl:variable name="translation" select="urn:entry/urn:procedure/urn:code/urn:translation"></xsl:variable>
      <div id="div[6]" class="tdTableBlock selectable block_protseduurid">
        <a id="part_uuringud" class="bookmarklink"></a>
        <hr/>
        <h2>Uuringud ja protseduurid</h2>
        <table class="tableWholePage check-box-center">
          <tr class="rowTitle">
            <th>Kuupäev</th>
            <th>Uuring / protseduur</th>
            <xsl:if test="$translation">
              <th class="show_cell_only_in_print">Alternatiivkood</th>
            </xsl:if>
            <th class="hide_in_print"><b><a id="uuring-list-link" status_text="Vaata kirjeldust;Peida kirjeldus" style="cursor:pointer;text-decoration:underline;">Vaata kirjeldust</a></b></th>
          </tr>
          <xsl:for-each select="urn:entry/urn:procedure">
            <tr class="inforow">
              <td>
                <xsl:call-template name="Kuupäev">
                  <xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
                </xsl:call-template>
              </td>
              <td>
                <xsl:for-each select="urn:code">
                  <span class="show_text_in_print"><xsl:value-of select="@code"/><xsl:text> - </xsl:text></span><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
              <xsl:if test="$translation">
                <td class="show_cell_only_in_print">
                  <xsl:for-each select="urn:code/urn:translation">
                    <xsl:value-of select="@code"/><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
              </xsl:if>
              <td class="hide_in_print">
                <input id="check_uuring_{position()}"  type="checkbox" class="regular-checkbox opening-checkbox"/>
                <label for="check_uuring_{position()}" class="nonselectable"></label>
              </td>
            </tr>
            <tr class="trOpen">
              <td colspan="4">
                <div id="div_uuring_{position()}" class="div_show_only_in_print openable">
                  <p><xsl:value-of select="urn:text"/></p>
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
                            <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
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

  <xsl:template name="Operatsioonid">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='SUR']">
      <div id="div[7]" class="tdTableBlock selectable block_operatsioonid hide_in_print">
        <a id="part_operatsioonid" class="bookmarklink"></a>
        <hr/>
        <h2>Operatsioonid</h2>
        <table class="tableWholePage check-box-center">
          <tr class="rowTitle">
            <th>Kuupäev</th>
            <th>Operatsiooni nimetus NCSP</th>
            <th>Alternatiivkood</th>
            <th>Anesteesia liik</th>
            <th class="hide_in_print">
              <a id="operatsioon-list-link" status_text="Vaata lisavahendeid ja kirjeldusi;Peida lisavahendid ja kirjeldused" style="cursor:pointer;text-decoration:underline;">Vaata lisavahendeid ja kirjeldusi</a>
            </th>
          </tr>
          <xsl:for-each select="urn:entry/urn:procedure">
            <tr class="inforow">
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
                  <span class="boldText"><xsl:value-of select="@code"/></span><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
                </xsl:for-each>
              </td>
              <td>
                <div id="div_anasteesia2"><xsl:value-of select="urn:methodCode/@displayName"/></div>
              </td>
              <td class="hide_in_print">
                <input id="check_operatsioon_{position()}" type="checkbox" class="regular-checkbox opening-checkbox"/>
                <label for="check_operatsioon_{position()}" class="nonselectable"></label>
              </td>
            </tr>
            <tr class="trOpen">
              <td colspan="5">
                <div id="div_operatsioon_{position()}"  class="div_show_only_in_print openable">
                  <xsl:for-each select="urn:entryRelationship/urn:supply/urn:code">
                    <p><xsl:value-of select="@displayName"/></p>
                  </xsl:for-each>
                  <xsl:for-each select="urn:text">
                    <xsl:if test="position() = 1">
                      <p style="height: 12px"></p>
                    </xsl:if>
                    <p class="wordwrap"><xsl:value-of select="."/></p>
                  </xsl:for-each>
                  <xsl:for-each select="urn:performer/urn:assignedEntity">
                    <xsl:if test="position() = 1">
                      <p style="height: 12px"></p>
                    </xsl:if>
                    <xsl:for-each select="urn:assignedPerson/urn:name">
                      <p>
                        <b>Teostaja: </b>
                        <span>
                          <xsl:call-template name="Nimi">
                            <xsl:with-param name="nimi" select="."/>
                          </xsl:call-template>
                          <xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
                            <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
                          </xsl:for-each>
                        </span>
                      </p>
                    </xsl:for-each>
                    <xsl:for-each select="ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
                      <p>
                        <b>Eriala: </b><span><xsl:value-of select="@extension"/><xsl:text> - </xsl:text><xsl:value-of select="@assigningAuthorityName"/></span>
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

  <xsl:template name="RadioloogiaUuringud">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='RG_PROC']">
      <div id="div[12]" class="tdTableBlock selectable block_protseduurid hide_in_print">
        <a id="part_radioloogiauuringud" class="bookmarklink"></a>
        <hr/>
        <h2>Radioloogilised uuringud</h2>
        <table class="tableWholePage check-box-center">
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
                <td>
                  <xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]">
                    <xsl:value-of select="@code"/><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td class="show_cell_only_in_print">
                  <xsl:for-each select="urn:code[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.')]/urn:translation">
                    <span class="show_text_in_print"><xsl:value-of select="@code"/><xsl:text> - </xsl:text></span><xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td>
                  <xsl:for-each select="urn:targetSiteCode[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.80.')]/urn:qualifier/urn:value">
                    <xsl:if test="position()>1"><br/></xsl:if>
                    <xsl:value-of select="@code"/><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td>
                  <xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
                    <xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td class="hide_in_print cell-text-align-center">
                  <input id="check_radioloogiaulesvote_{$index}"  type="checkbox" class="regular-checkbox opening-checkbox" />
                  <label for="check_radioloogiaulesvote_{$index}" class="nonselectable"></label>
                </td>
                <td class="hide_in_print">
                  <input id="check_radioloogiauuring_{$index}"  type="checkbox" class="regular-checkbox opening-checkbox" />
                  <label for="check_radioloogiauuring_{$index}" class="nonselectable"></label>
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
                          <p><xsl:value-of select="."/></p>
                          <br/>
                        </xsl:for-each>
                        <xsl:for-each select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.262.')]">
                          <p>
                            <b>Tulemus: </b><xsl:value-of select="@displayName"/><br/>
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
                            <xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
                              <b>Eriala: </b><span><xsl:value-of select="@extension"/><xsl:text> - </xsl:text><xsl:value-of select="@assigningAuthorityName"/></span>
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
                        <b>Accession number: </b><xsl:value-of select="@extension"/><br/>
                      </xsl:for-each>
                      <xsl:for-each select="urn:id[@root='1.3.6.1.4.1.28284.6.2.4.38']">
                        <b>SUID: </b><xsl:value-of select="@extension"/><br/>
                      </xsl:for-each>
                    </p>
                    <br/>
                    <p>
                      <xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='RAD']/urn:value">
                        <b>Kiirgusdoos: </b><xsl:value-of select="@value"/><xsl:text> </xsl:text><xsl:value-of select="@unit"/><br/>
                      </xsl:for-each>
                      <xsl:for-each select="urn:author/urn:assignedAuthor/urn:id[@root='1.3.6.1.4.1.3516.13.3.1.1.2.7.17']">
                        <b>Seadme number: </b><xsl:value-of select="@extension"/><br/>
                      </xsl:for-each>
                      <xsl:for-each select="urn:author/urn:assignedAuthor/urn:assignedAuthoringDevice/urn:manufacturerModelName">
                        <b>Seadme tüüp: </b><xsl:value-of select="."/><br/>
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
                              <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
                            </xsl:for-each>
                          </span>
                          <br/>
                        </xsl:for-each>
                        <xsl:for-each select="urn:representedOrganization/urn:name">
                          <b>Tervishoiuasutus: </b>
                          <span>
                            <xsl:value-of select="."/>
                            <xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
                              <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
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
      <div id="div[6]" class="tdTableBlock selectable block_protseduurid hide_in_print">
        <a id="part_patoloogiauuringud" class="bookmarklink"></a>
        <hr/>
        <h2>Patoloogia uuringud</h2>
        <table class="tableWholePage check-box-center">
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
            <xsl:for-each select="urn:observation">
              <tr class="inforow">
                <td rowspan="{count(urn:value)}">
                  <xsl:for-each select="ext:specimen/ext:productOf/ext:process">
                    <xsl:call-template name="Kuupäev">
                      <xsl:with-param name="kuupäev" select="ext:effectiveTime/@value"/>
                    </xsl:call-template>
                  </xsl:for-each>
                </td>
                <td rowspan="{count(urn:value)}">
                  <xsl:for-each select="urn:code">
                    <span class="show_text_in_print"><xsl:value-of select="@code"/><xsl:text> - </xsl:text></span><xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td rowspan="{count(urn:value)}" class="show_cell_only_in_print">
                  <xsl:for-each select="urn:code/urn:translation">
                    <xsl:value-of select="@code"/><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td rowspan="{count(urn:value)}">
                  <xsl:for-each select="ext:specimen/ext:productOf/ext:process/ext:targetSiteCode">
                    <xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td rowspan="{count(urn:value)}">
                  <xsl:for-each select="ext:specimen">
                    <xsl:value-of select="ext:id/@extension"/><xsl:text> - </xsl:text><xsl:value-of select="ext:specimenNatural/ext:code/@displayName"/>
                  </xsl:for-each>
                </td>
                <td rowspan="{count(urn:value)}">
                  <xsl:for-each select="ext:specimen/ext:subjectOf1/ext:specimenObservationEvent[ext:code/@code='SPECVALUE']/ext:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.271.')]">
                    <xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td>
                  <xsl:for-each select="urn:value[1]">
                    <xsl:value-of select="@displayName"/>
                  </xsl:for-each>
                </td>
                <td rowspan="{count(urn:value)}" class="hide_in_print">
                  <input id="check_patoloogiauuring_{$index}"  type="checkbox" class="regular-checkbox opening-checkbox" />
                  <label for="check_patoloogiauuring_{$index}" class="nonselectable"></label>
                </td>
              </tr>
              <xsl:for-each select="urn:value">
                <xsl:if test="position() > 1">
                  <tr class="inforow">
						        <td><xsl:value-of select="@displayName"/></td>
                  </tr>
                </xsl:if>
              </xsl:for-each>
              <xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='PROC']">
                <tr class="trOpen">
                  <td colspan="8">
                    <div id="div_patoloogiauuring_{$index}" class="div_show_only_in_print openable">
                      <xsl:for-each select="urn:text">
                        <p><xsl:value-of select="."/></p>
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
                          <xsl:for-each select="urn:assignedEntity/ext:asLicencedEntity/ext:id[@root='1.3.6.1.4.1.28284.6.2.1.4.1']">
                            <b>Eriala: </b><span><xsl:value-of select="@extension"/><xsl:text> - </xsl:text><xsl:value-of select="@assigningAuthorityName"/></span>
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
        <a id="part_analyysid" class="bookmarklink"></a>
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
        <input id="check_analysis_all_col"  type="checkbox" class="regular-checkbox"/>
        <label for="check_analysis_all_col" class="nonselectable"></label>
      </td>
      <td></td>
      <td></td>
      <td></td>
      <!-- $allTimeNodeList distinct -->
      <xsl:for-each select="$allTimeNodeList">
        <xsl:variable name="time" select="."></xsl:variable>
        <xsl:variable name="position" select="position() - 1"></xsl:variable>
        <xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
          <td title="Printimiseks märgista kast">
            <input id="check_analysis_col_{position()}" type="checkbox" class="regular-checkbox"/>
            <label for="check_analysis_col_{position()}" class="nonselectable"></label>
          </td>
        </xsl:if>
      </xsl:for-each>
    </tr>
                
    <!-- header -->
                
    <tr class="rowTitle">
      <th title="Vali kõik analüüsid printimiseks">
        <input id="check_analysis_all_row" type="checkbox" class="regular-checkbox"/>
        <label for="check_analysis_all_row" class="nonselectable"></label>
      </th>
      <th>Analüüs</th>
      <th>Parameeter</th >
      <th>Referentsväärtus ja ühik</th>
      <xsl:for-each select="$allTimeNodeList">
        <xsl:variable name="time" select="."></xsl:variable>
        <xsl:variable name="position" select="position() - 1"></xsl:variable>
        <xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
          <th>
            Vastus (<xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="$time/@value"></xsl:with-param></xsl:call-template>)
          </th>
        </xsl:if>
      </xsl:for-each>
    </tr>
                
      <!-- väärtused -->
                
      <xsl:for-each select="$procedureNodeList">
        <xsl:variable name="procedure" select="."></xsl:variable>
        <xsl:for-each select="urn:entryRelationship/urn:observation">
          <xsl:variable name="param" select="."></xsl:variable>
          <xsl:variable name="spec">
            <xsl:value-of select="urn:referenceRange/urn:observationRange/urn:text"/>
            <xsl:for-each select="urn:specimen/urn:specimenRole/urn:specimenPlayingEntity/urn:desc">
              <xsl:text> </xsl:text><xsl:value-of select="."/>
            </xsl:for-each>
          </xsl:variable>
          <tr>
            <td title="Printimiseks märgista kast" style="word-wrap:break-word">
              <input id="check_analysis_row_{position()}" type="checkbox" class="regular-checkbox"/>
              <label for="check_analysis_row_{position()}" class="nonselectable"></label>
            </td>
            <td style="text-align:left;word-wrap:break-word;" title="{urn:code/@displayName}"><xsl:value-of select="$procedure/urn:code/@displayName"/></td>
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
            <td style="text-align:left;word-wrap:break-word;"><xsl:value-of select="$spec"/></td>
            <xsl:for-each select="$allTimeNodeList">
              <xsl:variable name="time" select="."></xsl:variable>
              <xsl:variable name="position" select="position() - 1"></xsl:variable>
              <xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
                <td class="abnormal_analysis_value_välja_kommenteeritud" title="{$spec}"><xsl:value-of select="$param/urn:entryRelationship/urn:observation[urn:effectiveTime/@value = $time/@value]/urn:value"/></td>
              </xsl:if>
            </xsl:for-each>
          </tr>
        </xsl:for-each>
      </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="Analüüsid">
    <xsl:variable name="data" select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='ANA']"/>
    <xsl:for-each select="$data">
      <div id="div[8]" class="tdTableBlock selectable block_analüüsid">
        <a id="part_analyysid" class="bookmarklink"></a>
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
                    <xsl:sort select="urn:code/@displayName"/>
                    <xsl:copy-of select="."/>
                  </xsl:for-each>
                </xsl:variable>
                
                <xsl:variable name="params">
                  <xsl:for-each select="urn:entry/urn:procedure/urn:entryRelationship/urn:observation">
                    <xsl:sort select="urn:code/@displayName"/>
                    <xsl:copy-of select="."/>
                  </xsl:for-each>
                </xsl:variable>
                
                <xsl:variable name="allTimeList">
                  <xsl:for-each select="urn:entry/urn:procedure/urn:effectiveTime">
                    <xsl:sort select="@value"/>
                    <xsl:copy-of select="."/>
                  </xsl:for-each>
                </xsl:variable>
                
                <xsl:choose>
                  <xsl:when test="system-property('xsl:vendor') = 'Microsoft'">
                    <xsl:call-template name="AnalüüsidSisu">
                      <xsl:with-param name="data" select="$data"/>
                      <xsl:with-param name="procedureNodeList" select="msxsl:node-set($procedures)/node()"/>
                      <xsl:with-param name="paramNodeList" select="msxsl:node-set($params)/node()"/>
                      <xsl:with-param name="allTimeNodeList" select="msxsl:node-set($allTimeList)/node()"/>
                    </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
                    <xsl:call-template name="AnalüüsidSisu">
                      <xsl:with-param name="data" select="$data"/>
                      <xsl:with-param name="procedureNodeList" select="exsl:node-set($procedures)/node()"/>
                      <xsl:with-param name="paramNodeList" select="exsl:node-set($params)/node()"/>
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
  
  <xsl:template name="AnalüüsidSisu">
    <xsl:param name="data"/>
    <xsl:param name="procedureNodeList"/>
    <xsl:param name="paramNodeList"/>
    <xsl:param name="allTimeNodeList"/>
      
    <!-- checkboxid -->
                
    <tr>
      <td title="Vali kõik kuupäevad printimiseks">
        <input id="check_analysis_all_col"  type="checkbox" class="regular-checkbox"/>
        <label for="check_analysis_all_col" class="nonselectable"></label>
      </td>
      <td></td>
      <td></td>
      <td></td>
      <!-- $allTimeNodeList distinct -->
      <xsl:for-each select="$allTimeNodeList">
        <xsl:variable name="time" select="."></xsl:variable>
        <xsl:variable name="position" select="position() - 1"></xsl:variable>
        <xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
          <td title="Printimiseks märgista kast">
            <input id="check_analysis_col_{position()}" type="checkbox" class="regular-checkbox"/>
            <label for="check_analysis_col_{position()}" class="nonselectable"></label>
          </td>
        </xsl:if>
      </xsl:for-each>
    </tr>
                
    <!-- header -->
                
    <tr class="rowTitle">
      <th title="Vali kõik analüüsid printimiseks">
        <input id="check_analysis_all_row" type="checkbox" class="regular-checkbox"/>
        <label for="check_analysis_all_row" class="nonselectable"></label>
      </th>
      <th>Analüüs</th>
      <th>Parameeter</th >
      <th>Referentsväärtus ja ühik</th>
      <xsl:for-each select="$allTimeNodeList">
        <xsl:variable name="time" select="."></xsl:variable>
        <xsl:variable name="position" select="position() - 1"></xsl:variable>
        <xsl:if test="position() = 1 or (position() > 1 and $time/@value != $allTimeNodeList[$position]/@value)">
          <th>
            Vastus (<xsl:call-template name="Kuupäev"><xsl:with-param name="kuupäev" select="$time/@value"></xsl:with-param></xsl:call-template>)
          </th>
        </xsl:if>
      </xsl:for-each>
    </tr>
                
    <!-- väärtused -->
    
    <xsl:for-each select="$procedureNodeList">
      <xsl:variable name="procedure" select="."></xsl:variable>
      <xsl:variable name="position1" select="position()"/>
      <xsl:if test="$position1 = 1 or ($position1 > 1 and not($procedureNodeList[$position1 - 1]/urn:code/@code = urn:code/@code))">
        <xsl:for-each select="$paramNodeList">
          <xsl:variable name="param" select="."></xsl:variable>
          <xsl:variable name="position2" select="position()"/>
          <xsl:if test="$position2 = 1 or ($position2 > 1 and not($paramNodeList[$position2 - 1]/urn:code/@code = urn:code/@code and $paramNodeList[$position2 - 1]/urn:referenceRange//urn:low/@value = urn:referenceRange//urn:low/@value and $paramNodeList[$position2 - 1]/urn:referenceRange//urn:high/@value = urn:referenceRange//urn:high/@value))">
            <xsl:if test="$data/urn:entry/urn:procedure[urn:code/@code = $procedure/urn:code/@code]/urn:entryRelationship/urn:observation[urn:code/@code = $param/urn:code/@code and (not(urn:referenceRange//urn:low/@value) or urn:referenceRange//urn:low/@value = $param/urn:referenceRange//urn:low/@value) and (not(urn:referenceRange//urn:high) or urn:referenceRange//urn:high/@value = $param/urn:referenceRange//urn:high/@value)]/urn:entryRelationship/urn:observation/urn:value/@value">
              <tr>
                <td title="Printimiseks märgista kast" style="word-wrap:break-word">
                  <input id="check_analysis_row_{position()}" type="checkbox" class="regular-checkbox"/>
                  <label for="check_analysis_row_{position()}" class="nonselectable"></label>
                </td>
                <td style="text-align:left;word-wrap:break-word;" title="{urn:code/@displayName}"><xsl:value-of select="$procedure/urn:code/@displayName"/></td>
                <td style="text-align:left;word-wrap:break-word;"><xsl:if test="not($param/urn:code/@code = 'ANA')"><xsl:value-of select="$param/urn:code/@displayName"/></xsl:if></td>
                <td style="text-align:left;word-wrap:break-word;">
                  <xsl:call-template name="Referents">
                    <xsl:with-param name="ref" select="$param/urn:referenceRange/urn:observationRange/urn:value"/>
                  </xsl:call-template>
                </td>
                <xsl:for-each select="$allTimeNodeList">
                  <xsl:variable name="time" select="."></xsl:variable>
                  <xsl:variable name="position3" select="position()"></xsl:variable>
                  <xsl:if test="$position3 = 1 or ($position3 > 1 and not($allTimeNodeList[$position3 - 1]/@value = $time/@value))">
                    <xsl:variable name="spec">
                      <xsl:value-of select="$param/urn:referenceRange/urn:observationRange/urn:value/urn:low/@value"/><xsl:text> - </xsl:text><xsl:value-of select="$param/urn:referenceRange/urn:observationRange/urn:value/urn:high/@value"/><xsl:text> </xsl:text><xsl:value-of select="$param/urn:referenceRange/urn:observationRange/urn:value/@unit"/>
                    </xsl:variable>
                    <xsl:variable name="abnormal">
                      <xsl:call-template name="LaboriVäärtusNormistVäljas">
                        <xsl:with-param name="andmed" select="$data/urn:entry/urn:procedure[urn:code/@code = $procedure/urn:code/@code and urn:effectiveTime/@value = $time/@value]/urn:entryRelationship/urn:observation[urn:code/@code = $param/urn:code/@code and (not(urn:referenceRange//urn:low/@value) or urn:referenceRange//urn:low/@value = $param/urn:referenceRange//urn:low/@value) and (not(urn:referenceRange//urn:high) or urn:referenceRange//urn:high/@value = $param/urn:referenceRange//urn:high/@value)]/urn:entryRelationship/urn:observation/urn:value"/>
                      </xsl:call-template>
                    </xsl:variable>
                    <td  class="{$abnormal}" title="{$spec}"><xsl:value-of select="$data/urn:entry/urn:procedure[urn:code/@code = $procedure/urn:code/@code and urn:effectiveTime/@value = $time/@value]/urn:entryRelationship/urn:observation[urn:code/@code = $param/urn:code/@code and (not(urn:referenceRange//urn:low/@value) or urn:referenceRange//urn:low/@value = $param/urn:referenceRange//urn:low/@value) and (not(urn:referenceRange//urn:high) or urn:referenceRange//urn:high/@value = $param/urn:referenceRange//urn:high/@value)]/urn:entryRelationship/urn:observation/urn:value/@value"/></td>
                  </xsl:if>
                </xsl:for-each>
              </tr>
            </xsl:if>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="LaboriVäärtus">
    <xsl:param name="andmed"/>
    <xsl:choose>
      <xsl:when test="$andmed/@value">
        <xsl:value-of select="$andmed/@value"/>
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
        <xsl:choose>
          <xsl:when test="$referents/urn:low/@inclusive='true'">
            <xsl:if test="number($referents/urn:low/@value) > number($väärtus)">abnormal_analysis_value</xsl:if>
          </xsl:when>
          <xsl:when test="not($referents/urn:low/@inclusive='true')">
            <xsl:if test="number($referents/urn:low/@value) >= number($väärtus)">abnormal_analysis_value</xsl:if>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="not($referents/urn:low/@value) and $referents/urn:high/@value">
        <xsl:choose>
          <xsl:when test="$referents/urn:high/@inclusive='true'">
            <xsl:if test="number($väärtus) > number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
          <xsl:when test="not($referents/urn:high/@inclusive='true')">
            <xsl:if test="number($väärtus) >= number($referents/urn:high/@value)">abnormal_analysis_value</xsl:if>
          </xsl:when>
        </xsl:choose>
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
      <xsl:when test="$ref/urn:low/@value and not($ref/urn:high/@value)">
        <xsl:text> &gt;</xsl:text>
        <xsl:if test="$ref/urn:low/@inclusive='true'">
          <xsl:text>=</xsl:text>
        </xsl:if>
        <xsl:value-of select="$ref/urn:low/@value"/>
      </xsl:when>
      <xsl:when test="not($ref/urn:low/@value) and $ref/urn:high/@value">
        <xsl:text> &lt;</xsl:text>
        <xsl:if test="$ref/urn:high/@inclusive='true'">
          <xsl:text>=</xsl:text>
        </xsl:if>
        <xsl:value-of select="$ref/urn:hith/@value"/>
      </xsl:when>
    </xsl:choose>
    <xsl:text> </xsl:text>
    <xsl:value-of select="$ref/@unit"/>
  </xsl:template>
  
  <xsl:template name="Immuniseerimine">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='IMM']/urn:entry/urn:procedure">
      <div id="div[9]" class="tdTableBlock selectable">
        <hr/>
        <table class="tableRight">
          <xsl:for-each select="urn:performer/urn:assignedEntity/urn:assignedPerson/urn:name">
            <tr>
              <td>
                <b>Immuniseerija: </b>
                <span>
                  <xsl:call-template name="Nimi">
                    <xsl:with-param name="nimi" select="."/>
                  </xsl:call-template>
                  <xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
                    <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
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
                <b>Vaktsiin: </b><xsl:value-of select="@code"/><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:consumable/urn:manufacturedProduct/urn:manufacturedMaterial/urn:lotNumberText">
            <tr>
              <td>
                <b>Partii nr: </b><span><xsl:value-of select="."/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:entryRelationship/urn:substanceAdministration/urn:doseQuantity">
            <tr>
              <td>
                <b>Annus: </b><span><xsl:value-of select="@value"/><xsl:text> </xsl:text><xsl:value-of select="@unit"/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:code[@code='IMM']/urn:qualifier/urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.1.43.')]">
            <tr class="show_table_row_in_print">
              <td>
                <b>Vanusegrupp: </b> <xsl:value-of select="@displayName"/>
              </td>
            </tr>
          </xsl:for-each>
        </table>
        <h2 class="inEnd">Immuniseerimine 
          <span>
            <xsl:call-template name="Kuupäev">
              <xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
            </xsl:call-template>
          </span>
        </h2>
        <h2 class="blueColor"><xsl:value-of select="urn:methodCode/@code"/><xsl:text> </xsl:text><xsl:value-of select="urn:methodCode/@displayName"/></h2>
        <table class="tableWholePage">
          <tr class="subHeader">
            <td colspan="3">Kõrvalnähud</td>
          </tr>
          <tr class="rowTitle">
            <th>Kuupäev</th>
            <th>Kõrvalnäht</th>
            <th>Märkija</th>
          </tr>
          <xsl:for-each select="urn:entryRelationship/urn:observation[urn:code/@code='DGN']">
            <tr>
              <td>
                <xsl:call-template name="Kuupäev">
                  <xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
                </xsl:call-template>
              </td>
              <td>
                <xsl:for-each select="urn:value">
                  <p><b><xsl:value-of select="@code"/></b><span><xsl:text> - </xsl:text><xsl:value-of select="@displayName"/></span></p>
                </xsl:for-each>
              </td>
              <td>
                <xsl:for-each select="urn:performer/urn:assignedEntity">
                  <xsl:for-each select="urn:assignedPerson/urn:name">
                    <xsl:call-template name="Nimi">
                      <xsl:with-param name="nimi" select="."/>
                    </xsl:call-template>
                    <xsl:for-each select="../../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
                      <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
                    </xsl:for-each>
                    <xsl:for-each select="../../ext:asLicencedEntity/ext:id">
                      <xsl:text> Eriala </xsl:text><xsl:value-of select="@extension"/><xsl:text> - </xsl:text><xsl:value-of select="@assigningAuthorityName"/>
                    </xsl:for-each>
                  </xsl:for-each>
                </xsl:for-each>
              </td>
            </tr>
          </xsl:for-each>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Töökorraldus">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='WORK']">
      <div id="div[10]" class="tdTableBlock selectable">
        <hr/>
        <h2 class="subHeader">Töökorralduse ja/või töökeskkonna ajutise või alalise muutmise vajadus, põhjus</h2>
        <table class="tableWholePage">
          <tr class="rowTitle">
            <th>Liik</th>
            <th>Põhjus</th>
            <th>Vajadus</th>
            <th>Alates</th>
            <th>Kuni</th>
          </tr>
          <xsl:for-each select="urn:entry/urn:observation">
            <tr>
              <td><xsl:value-of select="urn:interpretationCode/@displayName"/></td>
              <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.30.') or starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.28.')]/@displayName"/></td>
              <td><xsl:value-of select="urn:value[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.31.') or starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.29.')]/@displayName"/></td>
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

  <xsl:template name="VäljastatudDokumendid">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='DOC']">
      <div id="div[11]" class="tdTableBlock selectable">
        <hr/>
        <h2 class="mainheader">Väljastatud dokumendid</h2>
        <xsl:if test="urn:entry/urn:act[urn:code/@code='CIW']">
          <table class="tableWholePage">
            <tr class="subHeader">
              <td colspan="4">Töövõimetuslehed</td>
            </tr>
            <tr class="rowTitle">
              <th>TVL Liik</th>
              <th>Number</th>
              <th>Algus</th>
              <th>Lõpp</th>
            </tr>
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
          <table class="tableWholePage">
            <tr class="subHeader">
              <td colspan="4">Teatised</td>
            </tr>
            <tr class="rowTitle">
              <th>Kuupäev</th>
              <th>Number</th>
              <th>Nimetus</th>
              <th>Väljastatud</th>
            </tr>
            <xsl:for-each select="urn:entry/urn:act[urn:code/@code='INFO']">
              <tr>
                <td>
                  <xsl:call-template name="Kuupäev">
                    <xsl:with-param name="kuupäev" select="urn:effectiveTime/@value"/>
                  </xsl:call-template>
                </td>
                <td><xsl:value-of select="urn:reference/urn:externalDocument/urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]/@extension"/></td>
                <td><xsl:value-of select="urn:reference/urn:externalDocument/urn:code/urn:originalText"/></td>
                <td><xsl:value-of select="urn:participant/urn:participantRole/urn:playingEntity/urn:name"/></td>
              </tr>
            </xsl:for-each>
          </table>
        </xsl:if>
        <xsl:for-each select="urn:entry/urn:act[urn:code[@code='HEALTH']]">
          <h2 class="subHeader inEnd show_in_print with_top_margin">Terviseseisundi kirjeldus</h2>
          <p class="show_in_print"><xsl:value-of select="urn:text"/></p>
        </xsl:for-each>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="TevislikuSeisundiKirjeldus">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='STATE']">
      <div id="seisundi_kirjeldus" class="tdTableBlock div_show_only_in_print">
        <hr/>
        <h2>Seisund väljakirjutamisel</h2>
        <xsl:for-each select="urn:entry/urn:observation/urn:value">
          <p><xsl:value-of select="@displayName"/></p>
        </xsl:for-each>
        <xsl:for-each select="urn:text/urn:paragraph/urn:content">
          <br/>
          <p><xsl:value-of select="."/></p>
        </xsl:for-each>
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
                <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
              </xsl:for-each>
            </h2>
          </div>
        </xsl:for-each>
        <table class="middleTable">
          <xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'tel:')]">
            <tr class="biggerText">
              <td>
                <b>Telefon: </b><span><xsl:value-of select="substring-after(@value, 'tel:')"/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:assignedAuthor/urn:telecom[starts-with(@value, 'mailto:')]">
            <tr class="biggerText">
              <td>
                <b>Email: </b>
                <a>
                  <xsl:attribute name="href">
                    <xsl:value-of select="@value"/>
                  </xsl:attribute>
                  <xsl:value-of select="substring-after(@value, 'mailto:')"/>
                </a>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:assignedAuthor/ext:asLicencedEntity/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.1.4.')]">
            <tr>
              <td>
                <b>Eriala: </b>
                <span><xsl:value-of select="@extension"/><xsl:text> - </xsl:text><xsl:value-of select="@assigningAuthorityName"/></span>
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
                      <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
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
                  <b>Telefon: </b><span><xsl:value-of select="substring-after(@value, 'tel:')"/></span>
                </td>
              </tr>
            </xsl:for-each>
            <xsl:for-each select="urn:telecom[starts-with(@value, 'mailto:')]">
              <tr class="show_table_row_in_print">
                <td>
                  <b>Email: </b><span><xsl:value-of select="substring-after(@value, 'mailto:')"/></span>
                </td>
              </tr>
            </xsl:for-each>
            <xsl:for-each select="urn:telecom[starts-with(@value, 'fax:')]">
              <tr class="show_table_row_in_print">
                <td>
                  <b>Faks: </b><span><xsl:value-of select="substring-after(@value, 'fax:')"/></span>
                </td>
              </tr>
            </xsl:for-each>
          </xsl:for-each>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="SuunatudEdasiRavile">
    <xsl:for-each select="urn:component/urn:structuredBody/urn:component/urn:section[urn:code/@code='HOSP']/urn:entry/urn:encounter[urn:code/@code='NXT']/urn:performer/urn:assignedEntity/urn:representedOrganization">
      <div id="div[12]" class="tdTableBlock selectable">
        <hr/>
        <h2 class="subHeader">Suunatud edasi ravile</h2>
        <h2>
          <span class="blueColor">
            <xsl:for-each select="urn:name">
              <xsl:value-of select="."/>
            </xsl:for-each>
          </span>
          <xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.')]">
            <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
          </xsl:for-each>
        </h2>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Perearst">
    <xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient/ext:asPatientOfOtherProvider/ext:providerOrganization">
      <div id="div[13]" class="tdTableBlock selectable">
        <hr/>
        <div class="divOnLeft">
          <h2 class="subHeader">Perearst</h2>
          <h2>
            <span class="blueColor">
              <xsl:call-template name="NimiExt">
                <xsl:with-param name="nimi" select="ext:contactParty/ext:contactPerson/ext:name"/>
              </xsl:call-template>
            </span>
            <xsl:for-each select="ext:contactParty/ext:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.4.')]">
              <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
            </xsl:for-each>
          </h2>
        </div>
        <table class="middleTable">
          <xsl:for-each select="ext:contactParty/ext:telecom[starts-with(@value, 'tel:')]">
            <tr class="biggerText">
              <td>
                <b>Telefon: </b><span><xsl:value-of select="substring-after(@value, 'tel:')"/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="ext:contactParty/ext:telecom[starts-with(@value, 'mailto:')]">
            <tr class="biggerText">
              <td>
                <b>Email: </b>
                <a>
                  <xsl:attribute name="href">
                    <xsl:value-of select="@value"/>
                  </xsl:attribute>
                  <xsl:value-of select="substring-after(@value, 'mailto:')"/>
                </a>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="ext:name">
            <tr>
              <td>
                <b>Praksise nimetus: </b><span><xsl:value-of select="."/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="ext:contactParty/ext:telecom[starts-with(@value, 'fax:')]">
            <tr>
              <td>
                <b>Faks: </b><span><xsl:value-of select="substring-after(@value, 'fax:')"/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:if test="ext:contactParty/ext:addr">
            <tr>
              <td>
                <b>Tegevuskoha aadressid: </b>
                <xsl:for-each select="ext:contactParty/ext:addr">
                  <p>
                    <xsl:call-template name="AadressExt">
                      <xsl:with-param name="addr" select="."/>
                    </xsl:call-template>
                  </p>
                </xsl:for-each>
              </td>
            </tr>
          </xsl:if>
        </table>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="Patsient">
    <xsl:for-each select="urn:recordTarget/urn:patientRole/urn:patient">
      <div class="tdTableBlock">
        <hr/>
        <div class="divOnLeft">
          <h2 class="subHeader inEnd">Patsient</h2>
          <h2>
            <span class="blueColor">
              <xsl:call-template name="Nimi">
                <xsl:with-param name="nimi" select="urn:name"/>
              </xsl:call-template>
            </span>
            <xsl:for-each select="../urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
              <xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text>
            </xsl:for-each>
          </h2>
        </div>
        <table class="middleTable">
          <xsl:for-each select="urn:administrativeGenderCode">
            <tr class="show_table_row_in_print">
              <td>
                <b>Sugu: </b><span><xsl:value-of select="@displayName"/></span>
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
                <b>Telefon: </b><span><xsl:value-of select="substring-after(@value, 'tel:')"/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="../urn:telecom[starts-with(@value, 'mailto:')]">
            <tr>
              <td>
                <b>Email: </b>
                <a>
                  <xsl:attribute name="href">
                    <xsl:value-of select="@value"/>
                  </xsl:attribute>
                  <xsl:value-of select="substring-after(@value, 'mailto:')"/>
                </a>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="urn:birthplace/urn:place/urn:addr">
            <tr class="show_table_row_in_print">
              <td>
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
                <b>Töökoht: </b><span><xsl:value-of select="."/></span>
              </td>
            </tr>
          </xsl:for-each>
          <xsl:for-each select="ext:patientPerson/ext:asEmployment/ext:jobCode">
            <tr>
              <td>
                <b>Amet: </b><span><xsl:value-of select="@displayName"/></span>
              </td>
            </tr>
          </xsl:for-each>
        </table>
        <xsl:if test="../../../urn:participant/urn:associatedEntity">
          <div class="shrinkedSize">
            <h2>Kontaktisik:</h2>
            <xsl:for-each select="../../../urn:participant/urn:associatedEntity">
              <h2 class="textMediumSize">
                <span class="blueColor">
                  <b>
                    <xsl:call-template name="Nimi">
                      <xsl:with-param name="nimi" select="urn:associatedPerson/urn:name"/>
                    </xsl:call-template>
                  </b>
                </span>
                <xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
                  <span class="grayColor"><xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text></span>
                </xsl:for-each>
              </h2>
              <xsl:for-each select="urn:code">
                <h2>Seos patsiendiga: <span><xsl:value-of select="@displayName"/></span></h2>
              </xsl:for-each>
              <xsl:for-each select="urn:telecom[starts-with(@value, 'tel:')]">
                <h2>Telefon: <span><xsl:value-of select="substring-after(@value, 'tel:')"/></span></h2>
              </xsl:for-each>
            </xsl:for-each>
          </div>
        </xsl:if>
        <xsl:if test="urn:guardian">
          <div class="shrinkedSize">
            <h2>Eestkostja:</h2>
            <xsl:for-each select="urn:guardian">
              <h2 class="textMediumSize">
                <span class="blueColor">
                  <xsl:call-template name="Nimi">
                    <xsl:with-param name="nimi" select="urn:guardianPerson/urn:name"/>
                  </xsl:call-template>
                </span>
                <xsl:for-each select="urn:id[starts-with(@root, '1.3.6.1.4.1.28284.6.2.2.')]">
                  <span class="grayColor"><xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text></span>
                </xsl:for-each>
              </h2>
              <xsl:for-each select="urn:code">
                <h2>Seos patsiendiga: <xsl:value-of select="@displayName"/></h2>
              </xsl:for-each>
            </xsl:for-each>
          </div>
        </xsl:if>
      </div>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="DokumendiAndmed">
    <div class="tdTableBlock shrinkedSize div_show_only_in_print">
      <hr/>
      <xsl:for-each select="urn:effectiveTime">
        <h2 class="textMediumSize">Dokument koostatud 
          <span class="lighter_text">
            <xsl:call-template name="Kuupäev">
              <xsl:with-param name="kuupäev" select="@value"/>
            </xsl:call-template>
          </span>
        </h2>
      </xsl:for-each>
      <xsl:for-each select="urn:languageCode">
        <h2 class="textMediumSize lighter_text">Dokumendi keel: <xsl:value-of select="@code"/></h2>
      </xsl:for-each>
      <xsl:for-each select="urn:confidentialityCode">
        <h2 class="textMediumSize lighter_text">Konfidentsiaalsus:</h2>
        <h2>Patsiendile: <span class="lighter_text"><xsl:value-of select="@displayName"/></span></h2>
        <xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.37.')]">
          <h2>Eestkostjale/usaldusisikule: <span class="lighter_text"><xsl:value-of select="@displayName"/></span></h2>
        </xsl:for-each>
        <xsl:for-each select="urn:translation[starts-with(@codeSystem, '1.3.6.1.4.1.28284.6.2.2.39.')]">
          <h2>Tervishoiutöötajale: <span class="lighter_text"><xsl:value-of select="@displayName"/></span></h2>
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
              <span><xsl:text> (</xsl:text><xsl:value-of select="@extension"/><xsl:text>)</xsl:text></span>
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
          <xsl:value-of select="urn:given"/><xsl:text> </xsl:text><xsl:value-of select="urn:family"/>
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
          <xsl:value-of select="ext:given"/><xsl:text> </xsl:text><xsl:value-of select="ext:family"/>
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
            <item><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:houseNumber">
            <item separator=" "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:additionalLocator">
            <item separator="-"><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:censusTract">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:precinct">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:city">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:county">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:postalCode">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/urn:country">
            <xsl:choose>
              <xsl:when test="text() = 'EST'">
                <item separator=", ">Eesti</item>
              </xsl:when>
              <xsl:otherwise>
                <item separator=", "><xsl:value-of select="."/></item>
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
            <item><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:houseNumber">
            <item separator=" "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:additionalLocator">
            <item separator="-"><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:censusTract">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:precinct">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:city">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:county">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:postalCode">
            <item separator=", "><xsl:value-of select="."/></item>
          </xsl:for-each>
          <xsl:for-each select="$addr/ext:country">
            <xsl:choose>
              <xsl:when test="text() = 'EST'">
                <item separator=", ">Eesti</item>
              </xsl:when>
              <xsl:otherwise>
                <item separator=", "><xsl:value-of select="."/></item>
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
      <xsl:text>.</xsl:text><xsl:value-of select="substring($kuupäev, 5, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 1, 4) != ''">
      <xsl:text>.</xsl:text><xsl:value-of select="substring($kuupäev, 1, 4)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 9, 2) != ''">
      <xsl:text> </xsl:text><xsl:value-of select="substring($kuupäev, 9, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 11, 2) != ''">
      <xsl:text>:</xsl:text><xsl:value-of select="substring($kuupäev, 11, 2)"/>
    </xsl:if>
    <xsl:if test="substring($kuupäev, 13, 2) != ''">
      <xsl:text>:</xsl:text><xsl:value-of select="substring($kuupäev, 13, 2)"/>
    </xsl:if>
  </xsl:template>
  
</xsl:stylesheet>