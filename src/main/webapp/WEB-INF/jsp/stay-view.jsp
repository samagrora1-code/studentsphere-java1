<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="PG details"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<p><a href="${ctx}/stays">&larr; Back to PG &amp; Hostel Finder</a></p>
<div class="detail">
  <div class="card">
    <c:if test="${not empty s.photo_ids}">
      <c:forTokens items="${s.photo_ids}" delims="," var="pid" varStatus="st"><c:if test="${st.first}"><img class="thumb big" alt="" src="${ctx}/img?id=${pid}"></c:if></c:forTokens>
      <c:if test="${s.photo_count > 1}"><div class="minis"><c:forTokens items="${s.photo_ids}" delims="," var="pid"><img class="mini" alt="Photo" src="${ctx}/img?id=${pid}"></c:forTokens></div></c:if>
    </c:if>
    <small><c:out value="${s.kind}"/></small>
    <h1 class="h1s"><c:out value="${s.name}"/></h1>
    <p><c:if test="${not empty s.address}"><c:out value="${s.address}"/><br></c:if><c:out value="${s.area}"/>, Bengaluru
       <c:if test="${not empty s.nearby_college}"><br>Near <c:out value="${s.nearby_college}"/></c:if></p>
    <c:if test="${not empty s.description}"><p class="desc"><c:out value="${s.description}"/></p></c:if>
    <c:if test="${not empty s.facilities}"><div class="chips"><c:forTokens items="${s.facilities}" delims="," var="f"><span class="chip"><c:out value="${f}"/></span></c:forTokens></div></c:if>
  </div>
  <aside class="card">
    <h3>Owner</h3>
    <p><c:out value="${s.owner_name}" default="Not provided"/></p>
    <c:choose>
      <c:when test="${not empty user}">
        <c:if test="${not empty s.owner_email}"><p><a href="mailto:<c:out value='${s.owner_email}'/>"><c:out value="${s.owner_email}"/></a></p></c:if>
        <c:if test="${not empty s.phone}">
          <p><a class="btn" href="tel:+91<c:out value='${s.phone}'/>">Call</a> <a class="btn alt" href="https://wa.me/91<c:out value='${s.phone}'/>">WhatsApp</a></p>
        </c:if>
      </c:when>
      <c:otherwise><p><a href="${ctx}/login">Log in</a> to see contact details.</p></c:otherwise>
    </c:choose>
  </aside>
</div>
<h2 class="sub">Sharing options</h2>
<c:choose>
  <c:when test="${not empty s.rooms}">
    <div class="grid">
      <c:forEach var="r" items="${s.rooms}">
        <div class="card roomcard">
          <h3><c:out value="${r.sharing}"/> Sharing &ndash;
            <c:choose><c:when test="${r.sharing == 1}">Private Room</c:when><c:when test="${r.sharing == 2}">Two Students</c:when><c:otherwise>Three Students</c:otherwise></c:choose></h3>
          <p class="price">&#8377;<fmt:formatNumber value="${r.rent}"/> <small>per month</small></p>
          <p><b>Rooms available:</b> <c:out value="${r.rooms_available}"/></p>
          <p class="desc"><c:choose><c:when test="${not empty r.room_description}"><c:out value="${r.room_description}"/></c:when><c:otherwise>No room description provided.</c:otherwise></c:choose></p>
          <p class="dep">Security deposit:
            <c:choose>
              <c:when test="${empty r.deposit}">Not Provided</c:when>
              <c:otherwise>&#8377;<fmt:formatNumber value="${r.deposit}"/><c:if test="${not empty r.deposit_refundable}"> (<c:out value="${r.deposit_refundable}"/>)</c:if></c:otherwise>
            </c:choose>
            <c:if test="${not empty r.deposit_conditions}"><br>Conditions: <c:out value="${r.deposit_conditions}"/></c:if></p>
        </div>
      </c:forEach>
    </div>
  </c:when>
  <c:otherwise>
    <div class="card"><b>Sharing details not provided</b>
      <p>Listed rent: &#8377;<fmt:formatNumber value="${s.rent}"/> per month. Security deposit: Not Provided.</p></div>
  </c:otherwise>
</c:choose>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
