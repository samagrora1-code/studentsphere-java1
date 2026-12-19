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
  <input name="max" type="number" min="0" placeholder="Max rent ₹" value="<c:out value='${param.max}'/>">
  <button class="btn alt">Search</button>
  <span id="msg" role="status"></span>
</form>
<div id="map"></div>
<div class="grid">
  <c:forEach var="s" items="${stays}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach>
</div>
<c:if test="${empty stays}"><p>No stays match. Raise the rent limit or change the area.</p></c:if>
<h2>Add accommodation</h2>
<c:choose>
<c:when test="${not empty user}">
<form method="post" action="${ctx}/stays" class="row" id="addStay">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input type="hidden" name="newLat" id="newLat"><input type="hidden" name="newLng" id="newLng">
  <input name="name" placeholder="Name" maxlength="120" required>
  <input name="area" placeholder="Area" maxlength="80" required>
  <input name="rent" type="number" min="1" placeholder="Rent per month ₹" required>
  <select name="kind"><option>PG Boys</option><option>PG Girls</option><option>PG Co-ed</option><option>Hostel Boys</option><option>Hostel Girls</option></select>
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="Phone (optional)">
  <label>Photo (optional) <input type="file" accept="image/*" data-target="image"></label>
  <input type="hidden" name="image">
  <img class="thumb preview" alt="Photo preview" hidden>
  <button class="btn">Add accommodation</button>
  <small>Click the map first to set the location.</small>
</form>
</c:when>
<c:otherwise><p><a href="${ctx}/login">Log in</a> to add accommodation.</p></c:otherwise>
</c:choose>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/map.js"></script>
<script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
