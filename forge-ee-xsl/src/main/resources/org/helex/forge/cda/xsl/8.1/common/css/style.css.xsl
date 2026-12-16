<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

	<xsl:template name="style.css">
		<xsl:text disable-output-escaping="yes"><![CDATA[

/*Taavi 20.03.2015 : MANTIS 2971 - lisada rida .text-content {white-spaceace:pre-line;}					*/
.text-content {
	white-space:pre-line;
}

*{
	box-sizing:border-box;
	margin: 0;
	padding: 0;
}

html {
	width: 100%;
}

body {
	background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADYAAAA2CAIAAAADJ/2KAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpDRTA2OUQzNTYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpDRTA2OUQzNDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
	color: #444e52;
	font-family: Helvetica, Arial, sans-serif;
	<!--line-height: 1;-->
}

h1 {
	color: #0094bb;
	font-size: 48px;
	font-weight: bold;
	text-transform: uppercase;
}

h2 {
	font-size: 24px;
	font-weight: bold;
	padding:20px 0 10px 0 ;
}

.code {
	color: #cdcdcd;
	font-size: 34px;
	font-weight: bold;
	padding: 0;
}

.gray-color {
	color: #cdcdcd;
}

.red-color {
    color:#FF4B4B;
}

h3 {
	font-size: 16px;
	padding: 10px 0;
}


ul, li {
	list-style: none;
}

table {
	border-collapse: collapse;
	border-spacing: 0;
	margin: 0 0 10px 0;
}

th {
	text-align: left;
}

td {
	background-clip: padding-box;
	text-align: left;
}

p {
	padding: 10px 0;
}

hr {
	clear: both;
}

a, a:visited {
	color: #0094bb;
	cursor: pointer;
	-webkit-touch-callout: none;
	-webkit-user-select: none;
	-moz-user-select: none;
	-ms-user-select: none;
	user-select: none;
}

a:hover {
	color: #994343;
}

#show-all-hidden-link {
	clear: both;
	margin-bottom: 20px;
	text-decoration: underline;
}

.list-link {
	text-decoration: underline;
}

/*ALGUS : Vaaria*/

.right {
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
	-moz-user-select: none;
	-ms-user-select: none;
	user-select: none;
}
/*lõpp : Vaaria*/

#whole-Page-Wrapper{
	width:100%;
}

/*ALGUS : Menüü stiil*/

#side-bar {
	background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAG4AAAAeCAIAAABCG7xtAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDpERURCMDgyQzYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDpERURCMDgyQjYzMTcxMUUyQTcyMDg2Qjg3NTI3NTQwRCIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3JpcHRpb24+IDwvcmRmOlJERj4gPC94OnhtcG1ldGE+IDw/eHBhY2tldCBlbmQ9InIiPz6HT+wdAAAGMklEQVR42pSaa1IcMQyEYfH9j8aBdoHEpEnXl26NazM/tszIY8t6tB7m9f39/fX19evr6/Pz83a77fHLy8uvP88e7D/3S43374Gqh2NN2Ct72h7vwf4VidP0mLQf76Kv9nj/ehd/Lra17H7e3t60zsfHh46jdbSyPtxjv9nTNPajN/vZK2v8eDz2WCLSS03bv/f7fQ/0colRCoWH1PZisUVAqpj2BEpfb7SLFmmhW6YWnwYSk95T1r/+PlaYSH2ceKxRSd+8WT3mX3O2jPxhP7StpaVtF5xnpiUp7XdFbQG1ZMX01qFWs4F4axqpbcfGaPke9HQ+jr7aDHOR+A09aff90l/F4mZ4kUC7oAjEoq1jpMa3dGRO4/lDt1wnNLdf2i0aFgJzDscxD7Ji6q+RR3O24m34rRV7w34WAYVcHixrpBLjKCZL1txYvbGpD2O/I9ralkNqlJdd5Oo4oQOq3PzsjaRdk/aaBtBYlg60qJZwscAFO9pI7XBByVrhWoRuSPwKQ/M4FBYO0TLt41hYNK4walq0za39ndBMid/oHUQNIk7A30iVjEbbCV+2I/tUdGraC08ljglqPhjt+vnjmGHLvYUbAWB0NWtr2WQIKAE3AXkjtX2W5kOf6sAaQT+ojODcjgEnAjQTJsNF6IyKJJgE3G/vdjTXfAGUg7tXWOGJxB3vEeneSPUGAb60gmCd7hP5CuUbONDYbXCIBKBhnT5uTXiCI0yAIGNL+DsXv9EvHPg5yRh8phoHtb3A2+olRBJhbQUdHIJ1r8+AY+FSqU8eh84eDAemhzLGaPa9XfAR88aEcaRqV4Y/Ilc4/ii1q2eMQp02UyvPHMfx2vWYGQ6stKud+bz55GststVlyTNU5SISaDgjM95IZUa/9hY09lhQbDsBsuc+f5xnGL7ym0Cw5YVYU5sDm7qA40BtnKWSyQTjAA2N4aJzTyK1QK2Pra90HGKCpSnpRw0aiW0kRmFDUQWQvcXTthkTfc/U8ETvwdYD80emKc6uIz2Kqo4WHaqiBcVxwvZt4KHREQ2FAI22rGj9ZgXQuqLq/Map6UgN+arWjrQ8MDtYZxFJ/JWtOWm1aBiRxsRLx+FXEfQox73L4/FoVB0rwBH9V5hJ5AfaQ0IJsGuqAyibKwFzrg2aRZsJMzPLcWOf+mYRYWggZCCOQxBgFsUile8Vjtx/ibq5W4I/NTi9sgtMSSTi40iNpMdSZn7LXhbrDWaIUSaKYxlXIKlEEx2mq8TF55d0DFluW6jWZoPVLPGl6vH2sxUBpLPlZnGkbquJ9g/VE41eQlX3rKLlpV/3DSMoRejr6j4yJJuSQrx7uiH9qOujR+nkyTb7E8Fl82PJEUXVgcrmQtQegS/ub3ZyM7ZpKWtvxI5GZI6H41BSFI0+sUkx+o0ZUjc6v8OOJ/lCoitlgsAV1eDSba7oiTkOtNrDTm0sjMWRoko3bYxxHEqEXRK7ufcKb9uL3+/3OEIXWt86sCoM8NEyYLpzoEZfw5jdDeMxpksioYZI7nha2r7fO4w8c5z/YrjxjbFBfy6aGF0jHFPMHaiR6I35ebT4eefFSBIZj/nujE9znPqFx7Sns3/OSsbBMy5IzDBNnjcr/1xIRIXfaOVjWAMjtUnBzVW9NSIaoZbuFpcWvKs54HWAWick0dmMu4qxK9ipwuq07uAXB2rD4ngBadF3k6pvrxjuxjYXY1GXoe2V7CtT31FT8CYnriviaogHX1HkjH0UkTpWkto9yq5txvLucJfL+1uaW1xFsPHRx+loFqnIaH19URGtzOZ2jS2QuLmP7a+oVwVlWChz8s6lDrt0r6Sd7nwcz3Rvjf9z0FmtJ485P8PgP6LsjpbjKQubA5UZTJDGu7q4d+b1aVQ7bNQfepqdn7LQZEyPMMUmmxdxh4lSpgmHI66uZ1j8H/qvTZUsdhXxeDzYvGHy0Qxx7OAeEnHmyCyqK92r8swMR9Tyv0Q41aWAxnt2JqQBPmvsVjmJjfr/QLVBka0RW6MhYik7qWYx47QjTLLzpG4VN8O8ufT8iLeNifF/GZ4Ql+O3/ncBnpn/ZHKmqqR12hT5RGSRUSrQysZ0J/6rghE8kp7njzMyPIa+9hIybNJvAQYAfz9WWzXiOS0AAAAASUVORK5CYII=');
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
	background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC0AAAAuCAYAAAC8jpA0AAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2hpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDowRUYzNkU2NjBEMjA2ODExODA4M0YwNTg3MTI3ODBBMCIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDo5MUI0MzU4NDYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDo5MUI0MzU4MzYyNkQxMUUyQjQzMkM1NDEzMzlBMzI3NiIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M2IChNYWNpbnRvc2gpIj4gPHhtcE1NOkRlcml2ZWRGcm9tIHN0UmVmOmluc3RhbmNlSUQ9InhtcC5paWQ6MDM4MDExNzQwNzIwNjgxMTgwODM5MUFFMzUwQkQyNjUiIHN0UmVmOmRvY3VtZW50SUQ9InhtcC5kaWQ6MEVGMzZFNjYwRDIwNjgxMTgwODNGMDU4NzEyNzgwQTAiLz4gPC9yZGY6RGVzY3Jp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');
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
	height: 100px;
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
}

input[type="checkbox"] + label{
	background-color: #fafafa;
	border: 1px solid #cacece;
	box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0 0 10px 0 rgba(0,0,0,0.05);
	padding: 9px;
	border-radius: 3px;
	display: inline-block;
	position: relative;
}

input[type="checkbox"] + label:active,  input[type="checkbox"]:checked + label:active{
	box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0 1px 3px rgba(0,0,0,0.1);
}

input[type="checkbox"]:checked + label{
	background-color: #e9ecee;
	border: 1px solid #adb8c0;
	box-shadow: 0 1px 2px rgba(0,0,0,0.05), inset 0 15px 10px 12px rgba(0,0,0,0.05), inset 15px 10px 12px rgba(255,255,255,0.1);
	color: #99a1a7;
}

input[type="checkbox"]:checked + label:after{
	content: '\2714';
	font-size: 14px;
	position: absolute;
	top: 0;
	left: 3px;
	color: #0094bb;
}
/*LÕPP : CHECKBOX STIIL*/

/*ALGUS : andbmeplokk*/

.data-block {
	padding: 10px 30px;
	/*position: relative;*/
	margin: 0 auto;
	overflow: hidden;
	width: 1085px;
	line-height: 1;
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

.white-table tr th {
	border: 1px solid #d5d9dc;
	height: 43px;
	padding: 10px 10px;
}

.white-table tr td {
    border: 1px solid #d5d9dc;
    height: 43px;
    padding: 0 10px;
}

.white-table tr:not(.tr-open):not(.sub-header) td {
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

.white-table .highlight {
	background-color: #ffff99;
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

.show-block {
	display: block;
}

.top-bottom-margin{
	margin: 20px 0;
}

.top-margin {
	margin-top: 20px;
}

.bottom-margin {
	margin-bottom: 10px;
}

.no-bottom-margin {
	margin-bottom: 0;
}

.no-top-padding {
	padding-top: 0;
}

.no-bottom-padding {
	padding-bottom: 0;
}

.table-list-padding table tr td {
    padding: 5px 20px 5px 0;
}

.show-cell-only-in-print {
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
	border: none;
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
/*Üldine epikriisi stiil:LÕPP*/

/*Surma tabeli stiil:ALGUS*/
#table-death {
	background-color: #0094bb;
	border-radius: 20px;
	color: #ffffff;
	margin: 5px 0;
	width: 100%;
}
#table-death td {
	border: 4px solid #f2f2f2;
	font-size: 16px;
	height: 44px;
	padding-left: 15px;
	padding-right: 30px;
	vertical-align: middle;
}
/*Surma tabeli stiil:LÕPP*/

/*Diagnoosi tabelis viimane lahter:ALGUS*/

.diagnosis-table-last-cell{
	width: 106px;
}

/*Diagnoosi tabelis viimane lahter:LÕPP*/

/*Objektiivse leiu tabeli stiil:ALGUS	*/

.leid-list-link{
	text-decoration: underline;
}
.red-left-border{
	box-shadow:inset 8px 0 0 -3px #bc1b21;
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
/*Objektiivse leiu tabeli stiil:LÕPP*/

		]]></xsl:text>

	</xsl:template>
</xsl:stylesheet>