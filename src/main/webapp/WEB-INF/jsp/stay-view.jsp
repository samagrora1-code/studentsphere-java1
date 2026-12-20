<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="PG details"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<p><a href="${ctx}/stays">&larr; Back to PG &amp; Hostel Finder</a></p>
<section class="property-head">
  <div><span class="eyebrow"><c:out value="${s.kind}"/></span><h1 class="property-title"><c:out value="${s.name}"/></h1>
    <p class="property-address"><i data-lucide="map-pin"></i> <c:if test="${not empty s.address}"><c:out value="${s.address}"/>, </c:if><c:out value="${s.area}"/>, Bengaluru
    <c:if test="${not empty s.nearby_college}"> · Near <c:out value="${s.nearby_college}"/></c:if></p></div>
</section>
<section class="property-gallery card" aria-label="Property photos">
  <c:choose><c:when test="${not empty s.photo_ids}">
    <div class="gallery-main"><c:forTokens items="${s.photo_ids}" delims="," var="pid" varStatus="st"><c:if test="${st.first}"><img id="mainPropertyPhoto" src="${ctx}/img?id=${pid}" alt="Main property photo" data-gallery-main></c:if></c:forTokens>
      <c:if test="${s.photo_count > 1}"><button type="button" class="gallery-view" id="viewAllPhotos">View all <c:out value="${s.photo_count}"/> photos</button></c:if>
    </div>
    <div class="gallery-thumbs"><c:forTokens items="${s.photo_ids}" delims="," var="pid" varStatus="st"><button type="button" class="gallery-thumb" data-photo-src="${ctx}/img?id=${pid}" aria-label="Show property photo ${st.count}"><img src="${ctx}/img?id=${pid}" alt="Property photo ${st.count}" loading="lazy"></button></c:forTokens></div>
  </c:when><c:otherwise><div class="gallery-placeholder"><i data-lucide="image"></i><span>Property photos have not been added yet.</span></div></c:otherwise></c:choose>
</section>
<dialog class="photo-dialog" id="photoDialog"><button type="button" class="dialog-close" id="closePhotos">Close</button><div class="dialog-photos"><c:if test="${not empty s.photo_ids}"><c:forTokens items="${s.photo_ids}" delims="," var="pid"><img src="${ctx}/img?id=${pid}" alt="Property gallery photo" loading="lazy"></c:forTokens></c:if></div></dialog>
<div class="property-layout">
  <div class="property-main">
    <section class="card property-section"><h2>About this property</h2><p class="desc property-description"><c:choose><c:when test="${not empty s.description}"><c:out value="${s.description}"/></c:when><c:otherwise>Property description has not been provided by the owner.</c:otherwise></c:choose></p>
      <c:if test="${not empty s.facilities}"><h3>Facilities and amenities</h3><div class="amenity-grid"><c:forTokens items="${s.facilities}" delims="," var="f"><span class="amenity"><i data-lucide="check-circle-2"></i><c:out value="${f}"/></span></c:forTokens></div></c:if>
    </section>
    <section class="property-section"><div class="sec-head"><h2>Room and sharing options</h2><span class="muted">Prices entered by the owner</span></div>
      <c:choose><c:when test="${not empty s.rooms}"><div class="room-detail-grid"><c:forEach var="r" items="${s.rooms}"><article class="card room-detail-card">
        <span class="room-type"><c:out value="${r.sharing}"/> Sharing</span><h3><c:choose><c:when test="${r.sharing == 1}">Private room</c:when><c:when test="${r.sharing == 2}">Two students</c:when><c:otherwise>Three students</c:otherwise></c:choose></h3>
        <p class="price">&#8377;<fmt:formatNumber value="${r.rent}" groupingUsed="true"/> <small>/ month</small></p>
        <p class="availability"><i data-lucide="bed-double"></i> <c:out value="${r.rooms_available}"/> room(s) available</p>
        <p class="desc room-description"><c:choose><c:when test="${not empty r.room_description}"><c:out value="${r.room_description}"/></c:when><c:otherwise>Room description not provided.</c:otherwise></c:choose></p>
        <div class="deposit-line"><b>Security deposit:</b> <c:choose><c:when test="${empty r.deposit}">Not provided</c:when><c:otherwise>&#8377;<fmt:formatNumber value="${r.deposit}" groupingUsed="true"/><c:if test="${not empty r.deposit_refundable}"> · <c:out value="${r.deposit_refundable}"/></c:if></c:otherwise></c:choose></div>
        <c:if test="${not empty r.deposit_conditions}"><p class="muted small-text">Conditions: <c:out value="${r.deposit_conditions}"/></p></c:if>
      </article></c:forEach></div></c:when><c:otherwise><div class="card"><b>Sharing details not provided</b><p>Listed rent: &#8377;<fmt:formatNumber value="${s.rent}" groupingUsed="true"/> per month.</p></div></c:otherwise></c:choose>
    </section>
    <c:if test="${not empty s.property_rules}"><section class="card property-section"><h2>Property rules</h2><p class="desc property-description"><c:out value="${s.property_rules}"/></p></section></c:if>
    <c:if test="${not empty s.faq}"><section class="card property-section"><h2>Frequently asked questions</h2><div class="desc property-description"><c:out value="${s.faq}"/></div></section></c:if>
    <section class="card property-section"><h2>Location and map</h2><p class="muted">Explore the property location and open directions to plan your visit.</p>
      <div id="propertyMap" data-lat="${s.lat}" data-lng="${s.lng}" data-name="<c:out value='${s.name}'/>" data-address="<c:out value='${s.address}, ${s.area}, Bengaluru'/>" aria-label="Map showing PG location"></div>
      <div class="map-actions"><button type="button" class="btn alt" id="propertyLocate">Use my location</button><a class="btn" id="directionsLink" target="_blank" rel="noopener" href="https://www.google.com/maps/dir/?api=1&amp;destination=${s.lat}%2C${s.lng}">Get directions</a><span id="propertyMapMsg" class="muted" role="status"></span></div>
      <h3 class="nearby-heading">Nearby places</h3><p class="muted small-text" id="nearbyStatus">Loading nearby places from OpenStreetMap when available…</p><div class="nearby-links">
        <a target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=colleges+near+<c:out value='${s.area}'/>+Bengaluru"><i data-lucide="graduation-cap"></i> Colleges</a>
        <a target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=bus+stops+near+<c:out value='${s.area}'/>+Bengaluru"><i data-lucide="bus"></i> Bus stops</a>
        <a target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=metro+stations+near+<c:out value='${s.area}'/>+Bengaluru"><i data-lucide="train-front"></i> Metro stations</a>
        <a target="_blank" rel="noopener" href="https://www.google.com/maps/search/?api=1&amp;query=hospitals+near+<c:out value='${s.area}'/>+Bengaluru"><i data-lucide="hospital"></i> Hospitals</a>
      </div>
    </section>
  </div>
  <aside class="property-aside"><section class="card owner-card"><h2>Contact owner</h2><p class="owner-name"><c:out value="${s.owner_name}" default="Not provided"/></p>
    <c:choose><c:when test="${not empty user}"><c:if test="${not empty s.owner_email}"><p><a href="mailto:<c:out value='${s.owner_email}'/>"><c:out value="${s.owner_email}"/></a></p></c:if><c:if test="${not empty s.phone}"><a class="btn contact-btn" href="tel:+91<c:out value='${s.phone}'/>"><i data-lucide="phone"></i> Call owner</a><a class="btn alt contact-btn" target="_blank" rel="noopener" href="https://wa.me/91<c:out value='${s.phone}'/>"><i data-lucide="message-circle"></i> WhatsApp</a></c:if></c:when><c:otherwise><p><a href="${ctx}/login">Log in</a> to see contact details.</p></c:otherwise></c:choose>
  </section>
  <section class="card property-section"><h3>Property information</h3><p><b>Type:</b> <c:out value="${s.kind}"/></p><p><b>Area:</b> <c:out value="${s.area}"/></p><c:if test="${not empty s.nearby_college}"><p><b>Nearby college:</b> <c:out value="${s.nearby_college}"/></p></c:if><p><b>Address:</b> <c:out value="${s.address}" default="Not provided"/></p></section></aside>
</div>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/property.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
