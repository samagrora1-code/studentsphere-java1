<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="title" value="Resource details"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<p><a href="${ctx}/items">&larr; Back to Resource Exchange</a></p>

<div class="card itemview">
  <c:choose>
    <c:when test="${not empty it.photo_ids}">
      <c:forTokens items="${it.photo_ids}" delims="," var="pid" varStatus="st"><c:if test="${st.first}"><img class="thumb big" alt="" src="${ctx}/img?id=${pid}"></c:if></c:forTokens>
      <c:if test="${it.photo_count > 1}"><div class="minis"><c:forTokens items="${it.photo_ids}" delims="," var="pid"><img class="mini" alt="Photo" src="${ctx}/img?id=${pid}"></c:forTokens></div></c:if>
    </c:when>
    <c:otherwise><div class="thumb ph big"><i data-lucide="package"></i><span>No photos added</span></div></c:otherwise>
  </c:choose>

  <small class="meta"><c:out value="${it.type}"/> <span class="sep" aria-hidden="true">|</span> <c:out value="${it.category}"/> <span class="sep" aria-hidden="true">|</span> <c:out value="${it.cond}"/></small>
  <h1 class="h1s"><c:out value="${it.name}"/></h1>
  <p class="price"><c:choose><c:when test="${it.price == 0}">Free</c:when><c:otherwise>&#8377;<fmt:formatNumber value="${it.price}"/></c:otherwise></c:choose></p>
  <c:if test="${not empty sellerName}"><p><i data-lucide="user"></i> Listed by <c:out value="${sellerName}"/></p></c:if>

  <h2>Description</h2>
  <c:choose>
    <c:when test="${not empty it.description}"><p class="desc"><c:out value="${it.description}"/></p></c:when>
    <c:otherwise><p>The seller has not added a description.</p></c:otherwise>
  </c:choose>

  <h2>Location</h2>
  <c:choose>
    <c:when test="${not empty it.lat and not empty it.lng}">
      <c:if test="${not empty it.area}"><p><i data-lucide="map-pin"></i> <c:out value="${it.area}"/></p></c:if>
      <div class="row">
        <a class="btn" target="_blank" rel="noopener" href="https://www.google.com/maps/dir/?api=1&amp;destination=${it.lat},${it.lng}"><i data-lucide="navigation"></i>Get directions</a>
      </div>
      <div id="imap" data-lat="${it.lat}" data-lng="${it.lng}" data-name="<c:out value='${it.name}'/>"></div>
    </c:when>
    <c:when test="${not empty it.area}"><p><i data-lucide="map-pin"></i> <c:out value="${it.area}"/> <small>(the seller did not mark a map pin)</small></p></c:when>
    <c:otherwise><p>The seller has not added a location.</p></c:otherwise>
  </c:choose>

  <h2>Contact</h2>
  <c:choose>
    <c:when test="${empty it.phone}"><p>Sample listing, no contact number.</p></c:when>
    <c:when test="${not empty user}">
      <p><a class="btn" href="tel:+91<c:out value='${it.phone}'/>"><i data-lucide="phone"></i>Call</a>
         <a class="btn alt" target="_blank" rel="noopener" href="https://wa.me/91<c:out value='${it.phone}'/>"><i data-lucide="message-circle"></i>WhatsApp</a></p>
    </c:when>
    <c:otherwise><p><a href="${ctx}/login">Log in</a> to see the seller's contact options.</p></c:otherwise>
  </c:choose>
  <p class="hint2">Meet in a public place and check the item before you pay.</p>

  <c:if test="${not empty user and (user.admin or user.id == it.user_id)}">
    <p><a class="btn alt" href="${ctx}/items/edit?id=${it.id}"><i data-lucide="pencil"></i>Edit</a>
    <form method="post" action="${ctx}/delete" class="inline" onsubmit="return confirm('Delete this listing?')">
      <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
      <input type="hidden" name="type" value="item"><input type="hidden" name="id" value="${it.id}">
      <button class="btn alt">Delete</button>
    </form></p>
  </c:if>
</div>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/item-view.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
