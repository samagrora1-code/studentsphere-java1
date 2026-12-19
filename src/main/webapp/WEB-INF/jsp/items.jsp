<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="Resource Exchange"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<h1>Resource Exchange</h1>
<form method="get" action="${ctx}/items" class="row">
  <input name="q" placeholder="Search by name or category" value="<c:out value='${param.q}'/>">
  <select name="type"><option value="">All types</option>
    <c:forEach var="t" items="Sale,Donation,Exchange"><option <c:if test="${param.type == t}">selected</c:if>>${t}</option></c:forEach></select>
  <select name="cond"><option value="">Any condition</option>
    <c:forEach var="t" items="New,Like New,Good"><option <c:if test="${param.cond == t}">selected</c:if>>${t}</option></c:forEach></select>
  <input name="max" type="number" min="0" placeholder="Max price ₹" value="<c:out value='${param.max}'/>">
  <button class="btn">Search</button>
</form>
<div class="grid">
  <c:forEach var="it" items="${items}"><%@ include file="/WEB-INF/jsp/item-card.jspf" %></c:forEach>
</div>
<c:if test="${empty items}"><p>No items match. Try another search.</p></c:if>
<h2>List an item</h2>
<c:choose>
<c:when test="${not empty user}">
<form method="post" action="${ctx}/items" class="row">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input name="name" placeholder="Item name" maxlength="120" required value="<c:out value='${param.name}'/>">
  <select name="category"><option>Books</option><option>Stationery</option><option>Electronics</option><option>Other</option></select>
  <select name="type"><option>Sale</option><option>Donation</option><option>Exchange</option></select>
  <select name="cond"><option>New</option><option>Like New</option><option>Good</option></select>
  <input name="price" type="number" min="0" placeholder="Price in ₹" required>
  <input name="phone" type="tel" pattern="[0-9]{10}" placeholder="10-digit phone" required>
  <label>Photo (optional) <input type="file" accept="image/*" data-target="image"></label>
  <input type="hidden" name="image">
  <img class="thumb preview" alt="Photo preview" hidden>
  <button class="btn">List item</button>
</form>
</c:when>
<c:otherwise><p><a href="${ctx}/login">Log in</a> to list an item.</p></c:otherwise>
</c:choose>
<script src="${ctx}/static/upload.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
