<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="title" value="PG & Hostel Finder"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<section class="finder-intro"><span class="eyebrow">Find a place that fits your campus life</span><h1>Find your PG or hostel</h1><p class="lead">Explore student accommodation, compare sharing options and see where each property is located.</p></section>
<form method="get" action="${ctx}/stays" class="finder-filters card" id="filter">
  <input type="hidden" name="lat" id="lat" value="<c:out value='${param.lat}'/>"><input type="hidden" name="lng" id="lng" value="<c:out value='${param.lng}'/>">
  <label class="filter-field">Area or location<input name="area" placeholder="Search area, e.g. TC Palya" value="<c:out value='${param.area}'/>"></label>
  <label class="filter-field">Nearby college<input name="college" placeholder="College name" value="<c:out value='${param.college}'/>"></label>
  <label class="filter-field">Maximum monthly rent (₹)<input name="max" type="number" min="0" placeholder="Any rent" value="<c:out value='${param.max}'/>"></label>
  <label class="filter-field">Room sharing<select name="sharing"><option value="">Any sharing</option><option value="1" <c:if test="${param.sharing == '1'}">selected</c:if>>1 Sharing</option><option value="2" <c:if test="${param.sharing == '2'}">selected</c:if>>2 Sharing</option><option value="3" <c:if test="${param.sharing == '3'}">selected</c:if>>3 Sharing</option></select></label>
  <label class="filter-field">Maximum deposit (₹)<input name="deposit" type="number" min="0" placeholder="Any deposit" value="<c:out value='${param.deposit}'/>"></label>
  <label class="filter-field">Property type<select name="kind"><option value="">All types</option><option <c:if test="${param.kind == 'PG Boys'}">selected</c:if>>PG Boys</option><option <c:if test="${param.kind == 'PG Girls'}">selected</c:if>>PG Girls</option><option <c:if test="${param.kind == 'PG Co-ed'}">selected</c:if>>PG Co-ed</option><option <c:if test="${param.kind == 'Hostel Boys'}">selected</c:if>>Hostel Boys</option><option <c:if test="${param.kind == 'Hostel Girls'}">selected</c:if>>Hostel Girls</option></select></label>
  <label class="filter-field">Facilities (comma-separated)<input name="facility" placeholder="e.g. Wi-Fi, Food" value="<c:out value='${param.facility}'/>"></label>
  <label class="filter-field">Sort by<select name="sort"><option value="newest">Recently added</option><option value="rent_asc" <c:if test="${param.sort == 'rent_asc'}">selected</c:if>>Lowest rent</option><option value="rent_desc" <c:if test="${param.sort == 'rent_desc'}">selected</c:if>>Highest rent</option><option value="deposit_asc" <c:if test="${param.sort == 'deposit_asc'}">selected</c:if>>Lowest deposit</option><option value="distance" <c:if test="${param.sort == 'distance'}">selected</c:if>>Nearest to me</option></select></label>
  <div class="filter-actions"><button type="button" class="btn alt" id="locate"><i data-lucide="locate-fixed"></i> Use my location</button><button class="btn"><i data-lucide="search"></i> Search PGs</button><a class="clear-filters" href="${ctx}/stays">Clear filters</a><span id="msg" role="status" class="muted"></span></div>
</form>
<div class="sec-head finder-results-head"><div><h2>Available PGs and hostels</h2><p class="muted"><c:out value="${fn:length(stays)}"/> matching listings</p></div><div class="view-toggle"><button type="button" class="btn alt active" id="listViewBtn">List view</button><button type="button" class="btn alt" id="mapViewBtn">Map view</button></div></div>
<div id="map" class="finder-map" hidden></div>
<div class="grid finder-grid" id="stayResults"><c:forEach var="s" items="${stays}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach></div>
<c:if test="${empty stays}"><div class="card empty-state"><h3>No matching PGs found</h3><p>Try changing your location, sharing type or rent limit.</p><a class="btn alt" href="${ctx}/stays">View all PGs</a></div></c:if>
<section class="list-cta"><div><h2>Own a PG or hostel?</h2><p class="muted">Share your accommodation with students looking nearby.</p></div><a class="btn" href="${ctx}/stays/new">List your PG</a></section>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script><script src="${ctx}/static/map.js"></script><script src="${ctx}/static/finder.js"></script><script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
