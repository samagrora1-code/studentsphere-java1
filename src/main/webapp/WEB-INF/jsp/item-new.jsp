<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="title" value="List Resources"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<c:set var="f" value="${not empty form ? form : param}"/>
<h1>List a resource</h1>
<p>Sell, donate or exchange books, stationery, electronics and other student essentials.</p>
<form method="post" action="${ctx}/items/new" class="col wide">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input name="name" placeholder="Item name" maxlength="120" required value="<c:out value='${f.name}'/>">
  <select name="category"><c:forTokens items="Books,Stationery,Electronics,Other" delims="," var="o"><option <c:if test="${f.category == o}">selected</c:if>>${o}</option></c:forTokens></select>
  <select name="type"><c:forTokens items="Sale,Donation,Exchange" delims="," var="o"><option <c:if test="${f.type == o}">selected</c:if>>${o}</option></c:forTokens></select>
  <select name="cond"><c:forTokens items="New,Like New,Good" delims="," var="o"><option <c:if test="${f.cond == o}">selected</c:if>>${o}</option></c:forTokens></select>
  <input name="price" type="number" min="0" placeholder="Price in &#8377;" required value="<c:out value='${f.price}'/>">
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="10-digit phone" required value="<c:out value='${f.phone}'/>">
  <textarea name="description" placeholder="Description (optional)" maxlength="1000"><c:out value="${f.description}"/></textarea>
  <div class="photo-field" data-name="image" data-max="4">
    <label>Photos (optional, up to 4) <input type="file" accept="image/*" multiple></label>
    <span class="previews"></span> <small class="hint"></small>
  </div>
  <div><button class="btn lg">List resource</button> <a class="btn alt" href="${ctx}/items">Cancel</a></div>
</form>
<script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
