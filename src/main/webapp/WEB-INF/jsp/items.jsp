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
  <input name="max" type="number" min="0" placeholder="Max price &#8377;" value="<c:out value='${param.max}'/>">
  <button class="btn">Search</button>
</form>
<div class="grid">
  <c:forEach var="it" items="${items}"><%@ include file="/WEB-INF/jsp/item-card.jspf" %></c:forEach>
</div>
<c:if test="${empty items}"><p>No items match. Try another search.</p></c:if>

<%@ include file="/WEB-INF/jsp/footer.jspf" %>
