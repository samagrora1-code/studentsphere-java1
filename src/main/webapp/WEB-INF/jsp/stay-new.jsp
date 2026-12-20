<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="title" value="List your PG"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<h1>List your PG</h1>
<p>For PG and hostel owners. Fill in the details, choose your sharing options, mark the location and add up to 4 photos.</p>
<c:set var="picked" value=",${fn:join(paramValues.sharing, ',')},"/>
<c:set var="facs" value=",${fn:join(paramValues.facility, ',')},"/>
<form method="post" action="${ctx}/stays/new" class="col wide" id="pgform">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input type="hidden" name="newLat" id="newLat" value="<c:out value='${param.newLat}'/>">
  <input type="hidden" name="newLng" id="newLng" value="<c:out value='${param.newLng}'/>">
  <h3>PG details</h3>
  <input name="name" placeholder="Name of PG" maxlength="120" required value="<c:out value='${param.name}'/>">
  <input name="owner" placeholder="Owner name" maxlength="80" required value="<c:out value='${param.owner}'/>">
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="Contact number (10 digits)" required value="<c:out value='${param.phone}'/>">
  <input name="email" type="email" placeholder="Owner email (optional)" maxlength="120" value="<c:out value='${param.email}'/>">
  <select name="kind">
    <c:forEach var="k" items="PG Boys,PG Girls,PG Co-ed,Hostel Boys,Hostel Girls"><option <c:if test="${param.kind == k}">selected</c:if>>${k}</option></c:forEach>
  </select>
  <input name="area" placeholder="Area, e.g. HSR Layout" maxlength="80" required value="<c:out value='${param.area}'/>">
  <input name="address" placeholder="Full address or landmark (optional)" maxlength="200" value="<c:out value='${param.address}'/>">
  <input name="college" placeholder="Nearby college (optional)" maxlength="120" value="<c:out value='${param.college}'/>">
  <textarea name="description" placeholder="Describe your PG (optional)" maxlength="1000"><c:out value="${param.description}"/></textarea>
  <h3>Property rules and FAQs (optional)</h3>
  <label class="fld">Property rules<textarea name="propertyRules" maxlength="1000" placeholder="Add check-in timings, visitor policy, smoking rules or other owner-provided rules."><c:out value="${param.propertyRules}"/></textarea></label>
  <label class="fld">Frequently asked questions<textarea name="faq" maxlength="2000" placeholder="Write one question and answer per line, for example: Is food included? — Mention your actual policy."><c:out value="${param.faq}"/></textarea></label>

  <h3>Facilities</h3>
  <div class="checks">
    <c:forTokens items="Wi-Fi,Food,Laundry,Parking,Housekeeping,Water Supply,Security,Study Area" delims="," var="f">
      <c:set var="needle" value=",${f},"/>
      <label class="chk"><input type="checkbox" name="facility" value="${f}" <c:if test="${fn:contains(facs, needle)}">checked</c:if>> ${f}</label>
    </c:forTokens>
  </div>

  <h3>Room sharing options</h3>
  <p class="hint2">Choose the options you offer. You don't need all three. Enter your own prices.</p>
  <c:forEach var="n" begin="1" end="3">
    <c:set var="needle" value=",${n},"/>
    <c:set var="kr" value="rent${n}"/><c:set var="kn" value="rooms${n}"/><c:set var="kt" value="roomdesc${n}"/>
    <c:set var="kd" value="deposit${n}"/><c:set var="kf" value="refundable${n}"/><c:set var="kc" value="conditions${n}"/>
    <label class="chk big"><input type="checkbox" name="sharing" value="${n}" <c:if test="${fn:contains(picked, needle)}">checked</c:if>>
      <c:choose><c:when test="${n == 1}">1 Sharing &ndash; Private Room</c:when><c:when test="${n == 2}">2 Sharing &ndash; Two Students</c:when><c:otherwise>3 Sharing &ndash; Three Students</c:otherwise></c:choose></label>
    <fieldset class="room-fields" id="room-${n}" hidden disabled>
      <label class="fld">Monthly rent (&#8377;)<input name="rent${n}" type="number" min="1" step="any" required value="<c:out value='${param[kr]}'/>"></label>
      <label class="fld">Number of rooms available<input name="rooms${n}" type="number" min="0" max="500" step="1" required value="<c:out value='${param[kn]}'/>"></label>
      <label class="fld">Room description<textarea name="roomdesc${n}" maxlength="500" required placeholder="Furniture, beds, cupboard, attached bathroom, space, study area..."><c:out value="${param[kt]}"/></textarea></label>
      <details class="more"><summary>Security deposit (optional)</summary>
        <input name="deposit${n}" type="number" min="0" step="any" placeholder="Deposit amount (&#8377;)" value="<c:out value='${param[kd]}'/>">
        <select name="refundable${n}"><option value="">Refund policy</option><c:forTokens items="Refundable,Non-refundable" delims="," var="o"><option <c:if test="${param[kf] == o}">selected</c:if>>${o}</option></c:forTokens></select>
        <input name="conditions${n}" placeholder="Deposit conditions" maxlength="300" value="<c:out value='${param[kc]}'/>">
      </details>
    </fieldset>
  </c:forEach>

  <h3>Location of the PG</h3>
  <div class="row"><button type="button" class="btn alt" id="here">Use my current location</button> <small id="pickmsg" role="status">Or click the map to mark the exact spot.</small></div>
  <div id="pickmap"></div>
  <h3>Photos</h3>
  <label>Photos (optional, up to 4) <input type="file" accept="image/*" multiple data-photos></label>
  <span class="previews"></span> <small class="hint"></small>
  <button class="btn lg">Submit PG details</button>
</form>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/pick.js"></script>
<script src="${ctx}/static/upload.js"></script>
<script src="${ctx}/static/sharing.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
