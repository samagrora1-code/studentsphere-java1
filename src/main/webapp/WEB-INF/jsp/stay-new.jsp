<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="title" value="List your PG"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<h1>List your PG</h1>
<p>For PG and hostel owners. Fill in the details, mark the location on the map, and add up to 4 photos.</p>
<form method="post" action="${ctx}/stays/new" class="col wide" id="pgform">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input type="hidden" name="newLat" id="newLat" value="<c:out value='${param.newLat}'/>">
  <input type="hidden" name="newLng" id="newLng" value="<c:out value='${param.newLng}'/>">
  <input name="name" placeholder="Name of PG" maxlength="120" required value="<c:out value='${param.name}'/>">
  <input name="owner" placeholder="Owner name" maxlength="80" required value="<c:out value='${param.owner}'/>">
  <input name="email" type="email" placeholder="Owner email (optional)" maxlength="120" value="<c:out value='${param.email}'/>">
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="Mobile number (10 digits)" required value="<c:out value='${param.phone}'/>">
  <select name="kind">
    <c:forEach var="k" items="PG Boys,PG Girls,PG Co-ed,Hostel Boys,Hostel Girls"><option <c:if test="${param.kind == k}">selected</c:if>>${k}</option></c:forEach>
  </select>
  <input name="rent" type="number" min="1" placeholder="Rent per month in ₹" required value="<c:out value='${param.rent}'/>">
  <input name="area" placeholder="Area, e.g. HSR Layout" maxlength="80" required value="<c:out value='${param.area}'/>">
  <input name="address" placeholder="Full address or landmark (optional)" maxlength="200" value="<c:out value='${param.address}'/>">
  <b>Location of the PG</b>
  <div class="row"><button type="button" class="btn alt" id="here">Use my current location</button> <small id="pickmsg" role="status">Or click the map to mark the exact spot.</small></div>
  <div id="pickmap"></div>
  <label>Photos (optional, up to 4) <input type="file" accept="image/*" multiple data-photos></label>
  <span class="previews"></span> <small class="hint"></small>
  <button class="btn">Submit PG details</button>
</form>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/pick.js"></script>
<script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
