<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="title" value="${isEdit ? 'Edit your PG' : 'List your PG'}"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<c:set var="f" value="${not empty form ? form : param}"/>
<c:choose>
  <c:when test="${not empty form}"><c:set var="picked" value="${form.picked}"/><c:set var="facs" value="${form.facs}"/></c:when>
  <c:otherwise><c:set var="picked" value=""/><c:set var="facs" value=""/></c:otherwise>
</c:choose>
<h1><c:out value="${isEdit ? 'Edit your PG' : 'List your PG'}"/></h1>
<p>For PG and hostel owners. Fill in the details, choose your sharing options, mark the location and add photos.</p>
<form method="post" action="${ctx}${action}" class="col wide" id="pgform">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <c:if test="${isEdit}"><input type="hidden" name="id" value="<c:out value='${stay.id}'/>"></c:if>
  <input type="hidden" name="newLat" id="newLat" value="<c:out value='${f.newLat}'/>">
  <input type="hidden" name="newLng" id="newLng" value="<c:out value='${f.newLng}'/>">
  <h3>PG details</h3>
  <input name="name" placeholder="Name of PG" maxlength="120" required value="<c:out value='${f.name}'/>">
  <input name="owner" placeholder="Owner name" maxlength="80" required value="<c:out value='${f.owner}'/>">
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="Contact number (10 digits)" required value="<c:out value='${f.phone}'/>">
  <input name="email" type="email" placeholder="Owner email (optional)" maxlength="120" value="<c:out value='${f.email}'/>">
  <select name="kind">
    <c:forEach var="k" items="PG Boys,PG Girls,PG Co-ed,Hostel Boys,Hostel Girls"><option <c:if test="${f.kind == k}">selected</c:if>>${k}</option></c:forEach>
  </select>
  <input name="area" placeholder="Area, e.g. HSR Layout" maxlength="80" required value="<c:out value='${f.area}'/>">
  <input name="address" placeholder="Full address or landmark (optional)" maxlength="200" value="<c:out value='${f.address}'/>">
  <input name="college" placeholder="Nearby college (optional)" maxlength="120" value="<c:out value='${f.college}'/>">
  <textarea name="description" placeholder="Describe your PG (optional)" maxlength="1000"><c:out value="${f.description}"/></textarea>
  <textarea name="notes" placeholder="Nearby places, bus stops, metro, hospitals (optional)" maxlength="500"><c:out value="${f.notes}"/></textarea>
  <textarea name="rules" placeholder="Property rules and restrictions, e.g. gate timings, visitors (optional)" maxlength="1000"><c:out value="${f.rules}"/></textarea>

  <h3>Facilities</h3>
  <div class="checks">
    <c:forTokens items="Wi-Fi,Food,Laundry,Parking,Housekeeping,Water Supply,Security,Study Area" delims="," var="fc">
      <c:set var="needle" value=",${fc},"/>
      <label class="chk"><input type="checkbox" name="facility" value="${fc}" <c:if test="${fn:contains(facs, needle)}">checked</c:if>> ${fc}</label>
    </c:forTokens>
  </div>

  <h3>Room sharing options</h3>
  <p class="hint2">Choose the options you offer. You don't need all three. Enter your own prices.<c:if test="${isEdit}"> Unticking an option removes it from the listing.</c:if></p>
  <c:forEach var="n" begin="1" end="3">
    <c:set var="needle" value=",${n},"/>
    <c:set var="kr" value="rent${n}"/><c:set var="kn" value="rooms${n}"/><c:set var="kt" value="roomdesc${n}"/>
    <c:set var="kd" value="deposit${n}"/><c:set var="kf" value="refundable${n}"/><c:set var="kc" value="conditions${n}"/>
    <label class="chk big"><input type="checkbox" name="sharing" value="${n}" <c:if test="${fn:contains(picked, needle)}">checked</c:if>>
      <c:choose><c:when test="${n == 1}">1 Sharing &ndash; Private Room</c:when><c:when test="${n == 2}">2 Sharing &ndash; Two Students</c:when><c:otherwise>3 Sharing &ndash; Three Students</c:otherwise></c:choose></label>
    <fieldset class="room-fields" id="room-${n}" hidden disabled>
      <label class="fld">Monthly rent (&#8377;)<input name="rent${n}" type="number" min="1" step="any" required value="<c:out value='${f[kr]}'/>"></label>
      <label class="fld">Number of rooms available<input name="rooms${n}" type="number" min="0" max="500" step="1" required value="<c:out value='${f[kn]}'/>"></label>
      <label class="fld">Room description<textarea name="roomdesc${n}" maxlength="500" required placeholder="Furniture, beds, cupboard, attached bathroom, space, study area..."><c:out value="${f[kt]}"/></textarea></label>
      <div class="photo-field" data-name="roomimage${n}" data-max="2">
        <c:if test="${isEdit}"><c:forEach var="er" items="${stay.rooms}"><c:if test="${er.sharing == n and not empty er.photo_ids}">
          <div class="existing"><c:forTokens items="${er.photo_ids}" delims="," var="pid"><label class="exph"><img src="${ctx}/img?id=${pid}" alt=""><span><input type="checkbox" name="removePhoto" value="${pid}"> Remove</span></label></c:forTokens></div>
        </c:if></c:forEach></c:if>
        <label class="fld">Room photos (optional, up to 2)<input type="file" accept="image/*" multiple></label>
        <span class="previews"></span> <small class="hint"></small>
      </div>
      <details class="more"><summary>Security deposit (optional)</summary>
        <input name="deposit${n}" type="number" min="0" step="any" placeholder="Deposit amount (&#8377;)" value="<c:out value='${f[kd]}'/>">
        <select name="refundable${n}"><option value="">Refund policy</option><c:forTokens items="Refundable,Non-refundable" delims="," var="o"><option <c:if test="${f[kf] == o}">selected</c:if>>${o}</option></c:forTokens></select>
        <input name="conditions${n}" placeholder="Deposit conditions" maxlength="300" value="<c:out value='${f[kc]}'/>">
      </details>
    </fieldset>
  </c:forEach>

  <h3>Location of the PG</h3>
  <input name="maplink" id="maplink" type="url" placeholder="Google Maps link (optional)" maxlength="500" value="<c:out value='${f.maplink}'/>">
  <small class="hint2">Paste a full Google Maps link to place the pin, or click the map below. For a short link (maps.app.goo.gl), open it first and copy the full address from your browser.</small>
  <div class="row"><button type="button" class="btn alt" id="here">Use my current location</button> <small id="pickmsg" role="status">Or click the map to mark the exact spot.</small></div>
  <div id="pickmap"></div>
  <h3>Photos</h3>
  <div class="photo-field" data-name="image" data-max="4">
    <c:if test="${isEdit and not empty stay.photo_ids}"><div class="existing"><c:forTokens items="${stay.photo_ids}" delims="," var="pid"><label class="exph"><img src="${ctx}/img?id=${pid}" alt=""><span><input type="checkbox" name="removePhoto" value="${pid}"> Remove</span></label></c:forTokens></div></c:if>
    <label>Property photos (optional, up to 4) <input type="file" accept="image/*" multiple></label>
    <span class="previews"></span> <small class="hint"></small>
  </div>
  <button class="btn lg"><c:out value="${isEdit ? 'Save changes' : 'Submit PG details'}"/></button>
  <c:if test="${isEdit}"><a class="btn alt" href="${ctx}/stays/view?id=${stay.id}">Cancel</a></c:if>
</form>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/geo.js"></script>
<script src="${ctx}/static/pick.js"></script>
<script src="${ctx}/static/upload.js"></script>
<script src="${ctx}/static/sharing.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
