<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="PG & Hostel Finder"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<h1>PG &amp; Hostel Finder</h1>
<form method="get" action="${ctx}/stays" class="row" id="filter">
  <input type="hidden" name="lat" id="lat" value="<c:out value='${param.lat}'/>">
  <input type="hidden" name="lng" id="lng" value="<c:out value='${param.lng}'/>">
  <button type="button" class="btn" id="locate">Use my current location</button>
  <input name="area" placeholder="Area, e.g. HSR" value="<c:out value='${param.area}'/>">
  <input name="max" type="number" min="0" placeholder="Max rent &#8377;" value="<c:out value='${param.max}'/>">
  <button class="btn alt">Search</button>
  <span id="msg" role="status"></span>
</form>
<div id="map"></div>
<div class="grid">
  <c:forEach var="s" items="${stays}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach>
</div>
<c:if test="${empty stays}"><p>No stays match. Raise the rent limit or change the area.</p></c:if>
<h2>Own a PG or hostel?</h2>
<p><a class="btn" href="${ctx}/stays/new">List your PG</a></p>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/map.js"></script>
<script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
