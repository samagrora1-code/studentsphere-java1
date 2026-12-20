<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="title" value="PG &amp; Hostel Finder"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<c:set var="facs" value=",${fn:join(paramValues.facility, ',')},"/>
<div class="finder-heading"><h1>PG &amp; Hostel Finder</h1><p>Search, filter and discover student accommodation near you.</p></div>
<form method="get" action="${ctx}/stays" class="filters card" id="filter">
  <input type="hidden" name="lat" id="lat" value="<c:out value='${param.lat}'/>">
  <input type="hidden" name="lng" id="lng" value="<c:out value='${param.lng}'/>">
  <div class="frow">
    <input name="area" placeholder="Search by location" value="<c:out value='${param.area}'/>">
    <input name="college" placeholder="Nearby college" value="<c:out value='${param.college}'/>">
    <input name="max" type="number" min="0" placeholder="Max monthly rent &#8377;" value="<c:out value='${param.max}'/>">
    <input name="maxdep" type="number" min="0" placeholder="Max security deposit &#8377;" value="<c:out value='${param.maxdep}'/>">
  </div>
  <div class="frow">
    <select name="sharing" aria-label="Sharing type">
      <option value="">Any sharing</option>
      <option value="1" <c:if test="${param.sharing == '1'}">selected</c:if>>1 Sharing</option>
      <option value="2" <c:if test="${param.sharing == '2'}">selected</c:if>>2 Sharing</option>
      <option value="3" <c:if test="${param.sharing == '3'}">selected</c:if>>3 Sharing</option>
    </select>
    <select name="gender" aria-label="Category">
      <option value="">Boys / Girls / Co-living</option>
      <c:forTokens items="Boys,Girls,Co-living" delims="," var="g"><option <c:if test="${param.gender == g}">selected</c:if>>${g}</option></c:forTokens>
    </select>
    <select name="sort" aria-label="Sort by">
      <option value="">Newest first</option>
      <option value="rent_asc" <c:if test="${param.sort == 'rent_asc'}">selected</c:if>>Lowest rent</option>
      <option value="rent_desc" <c:if test="${param.sort == 'rent_desc'}">selected</c:if>>Highest rent</option>
      <option value="distance" <c:if test="${param.sort == 'distance'}">selected</c:if>>Nearest to me</option>
    </select>
  </div>
  <details class="facs" <c:if test="${fn:length(paramValues.facility) > 0}">open</c:if>>
    <summary>Facilities and amenities</summary>
    <div class="checks">
      <c:forTokens items="Wi-Fi,Food,Laundry,Parking,Housekeeping,Water Supply,Security,Study Area" delims="," var="f">
        <c:set var="needle" value=",${f},"/>
        <label class="chk"><input type="checkbox" name="facility" value="${f}" <c:if test="${fn:contains(facs, needle)}">checked</c:if>> ${f}</label>
      </c:forTokens>
    </div>
  </details>
  <div class="frow">
    <button class="btn"><i data-lucide="search"></i>Search</button>
    <a class="btn alt" href="${ctx}/stays">Clear</a>
    <button type="button" class="btn alt" id="locate"><i data-lucide="locate-fixed"></i>Use my location</button>
    <input id="manual" placeholder="Or type your area or college" aria-label="Your location">
    <button type="button" class="btn alt" id="manualGo">Set location</button>
  </div>
  <p id="msg" class="hint2" role="status"></p>
</form>
<div class="viewbar">
  <div class="view-switch" role="group" aria-label="PG results layout">
    <button type="button" class="btn" id="vboth" aria-pressed="true"><i data-lucide="columns-2"></i>Split view</button>
    <button type="button" class="btn alt" id="vlist" aria-pressed="false"><i data-lucide="layout-grid"></i>List view</button>
    <button type="button" class="btn alt" id="vmap" aria-pressed="false"><i data-lucide="map"></i>Map view</button>
  </div>
  <small><c:out value="${fn:length(stays)}"/> PG result(s)</small>
</div>
<div class="results-layout" id="resultsLayout">
  <section id="listView" aria-label="PG listings">
    <div class="grid"><c:forEach var="s" items="${stays}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach></div>
    <c:if test="${empty stays}"><p class="card">No PGs match these filters. Try raising the rent limit or clearing some filters.</p></c:if>
  </section>
  <section id="mapView" aria-label="PG locations">
    <div class="map-panel">
      <div class="map-panel-head"><b>PG locations</b><span>Choose a marker to view details</span></div>
      <div id="map"></div>
    </div>
  </section>
</div>
<h2 class="sub">Own a PG or hostel?</h2>
<p><a class="btn" href="${ctx}/stays/new">List your PG</a></p>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/map.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
