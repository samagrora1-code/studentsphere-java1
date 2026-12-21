<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="title" value="Edit resource"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<c:set var="f" value="${form}"/>
<h1>Edit resource</h1>
<form method="post" action="${ctx}/items/edit" class="col wide">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input type="hidden" name="id" value="<c:out value='${item.id}'/>">
  <input name="name" placeholder="Product name" maxlength="120" required value="<c:out value='${f.name}'/>">
  <select name="category"><c:forTokens items="Books,Stationery,Electronics,Other" delims="," var="o"><option <c:if test="${f.category == o}">selected</c:if>>${o}</option></c:forTokens></select>
  <select name="type"><c:forTokens items="Sale,Donation,Exchange" delims="," var="o"><option <c:if test="${f.type == o}">selected</c:if>>${o}</option></c:forTokens></select>
  <select name="cond"><c:forTokens items="New,Like New,Good" delims="," var="o"><option <c:if test="${f.cond == o}">selected</c:if>>${o}</option></c:forTokens></select>
  <input name="price" type="number" min="0" placeholder="Price in &#8377;" required value="<c:out value='${f.price}'/>">
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="10-digit phone" required value="<c:out value='${f.phone}'/>">
  <textarea name="description" placeholder="Description (optional)" maxlength="1000"><c:out value="${f.description}"/></textarea>
  <h3>Location (optional)</h3>
  <input type="hidden" name="newLat" id="newLat" value="<c:out value='${f.newLat}'/>">
  <input type="hidden" name="newLng" id="newLng" value="<c:out value='${f.newLng}'/>">
  <input name="area" placeholder="Area or landmark, e.g. HSR Layout (optional)" maxlength="80" value="<c:out value='${f.area}'/>">
  <div class="row"><button type="button" class="btn alt" id="here">Use my current location</button> <button type="button" class="btn alt" id="clearpin">Clear location</button> <small id="pickmsg" role="status">Or click the map to mark where the item is.</small></div>
  <div id="pickmap"></div>
  <h3>Photos</h3>
  <div class="photo-field" data-name="image" data-max="4">
    <c:if test="${not empty item.photo_ids}"><div class="existing"><c:forTokens items="${item.photo_ids}" delims="," var="pid"><label class="exph"><img src="${ctx}/img?id=${pid}" alt=""><span><input type="checkbox" name="removePhoto" value="${pid}"> Remove</span></label></c:forTokens></div></c:if>
    <label>Photos (optional, up to 4) <input type="file" accept="image/*" multiple></label>
    <span class="previews"></span> <small class="hint"></small>
  </div>
  <div><button class="btn lg">Save changes</button> <a class="btn alt" href="${ctx}/items">Cancel</a></div>
</form>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/pick.js"></script>
<script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
