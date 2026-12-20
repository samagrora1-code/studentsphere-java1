<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="title" value="PG details"/>
<c:set var="leaflet" value="true"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<p><a href="${ctx}/stays">&larr; Back to PG &amp; Hostel Finder</a></p>

<%-- 1. Photo gallery --%>
<c:choose>
  <c:when test="${not empty s.photo_ids}">
    <div class="gal n${s.photo_count > 4 ? 4 : s.photo_count}" data-ids="<c:out value='${s.photo_ids}'/>" data-base="${ctx}/img?id=">
      <c:forTokens items="${s.photo_ids}" delims="," var="pid" varStatus="st">
        <c:if test="${st.index < 4}"><button type="button" class="gp gp${st.index}" data-i="${st.index}" aria-label="Open photo ${st.count}"><img src="${ctx}/img?id=${pid}" alt=""></button></c:if>
      </c:forTokens>
      <button type="button" class="btn alt gall" data-i="0">View all <c:out value="${s.photo_count}"/> photos</button>
    </div>
  </c:when>
  <c:otherwise><div class="thumb ph big"><i data-lucide="building-2"></i><span>The owner has not added photos yet</span></div></c:otherwise>
</c:choose>

<%-- 2. Name, address, category --%>
<section class="dsec">
  <small class="tag"><c:out value="${s.kind}"/></small>
  <h1 class="h1s"><c:out value="${s.name}"/></h1>
  <p class="addr"><i data-lucide="map-pin"></i><span><c:if test="${not empty s.address}"><c:out value="${s.address}"/>, </c:if><c:out value="${s.area}"/>, Bengaluru
    <c:if test="${not empty s.nearby_college}"> &middot; Near <c:out value="${s.nearby_college}"/></c:if></span></p>
  <a class="btn" href="#contact"><i data-lucide="phone"></i>Contact owner</a>
  <c:if test="${not empty user and (user.admin or user.id == s.user_id)}"><a class="btn alt" href="${ctx}/stays/edit?id=${s.id}"><i data-lucide="pencil"></i>Edit this PG</a></c:if>
</section>

<%-- 3. Rent, deposit, availability --%>
<section class="dsec facts3">
  <div class="fact"><small>Monthly rent</small><b>&#8377;<fmt:formatNumber value="${s.min_rent}"/></b><span><c:out value="${not empty s.rooms ? 'starting from' : 'as listed'}"/></span></div>
  <div class="fact"><small>Security deposit</small>
    <c:choose>
      <c:when test="${not empty s.min_deposit}"><b>&#8377;<fmt:formatNumber value="${s.min_deposit}"/></b><span>starting from, varies by sharing</span></c:when>
      <c:otherwise><b>Not Provided</b><span>ask the owner</span></c:otherwise>
    </c:choose></div>
  <div class="fact"><small>Rooms available</small>
    <c:choose>
      <c:when test="${not empty s.rooms}"><b><c:out value="${s.total_rooms}"/></b><span>across all sharing options</span></c:when>
      <c:otherwise><b>Not provided</b><span>sharing details not provided</span></c:otherwise>
    </c:choose></div>
</section>

<%-- 4. Facilities --%>
<section class="dsec">
  <h2>Facilities and amenities</h2>
  <c:choose>
    <c:when test="${not empty s.facilities}">
      <div class="facgrid"><c:forTokens items="${s.facilities}" delims="," var="f">
        <div class="fac"><i data-lucide="<c:choose><c:when test="${f == 'Wi-Fi'}">wifi</c:when><c:when test="${f == 'Food'}">utensils</c:when><c:when test="${f == 'Laundry'}">shirt</c:when><c:when test="${f == 'Parking'}">car</c:when><c:when test="${f == 'Housekeeping'}">sparkles</c:when><c:when test="${f == 'Water Supply'}">droplets</c:when><c:when test="${f == 'Security'}">shield-check</c:when><c:otherwise>book-open</c:otherwise></c:choose>"></i><span><c:out value="${f}"/></span></div>
      </c:forTokens></div>
    </c:when>
    <c:otherwise><p>The owner has not listed facilities.</p></c:otherwise>
  </c:choose>
</section>

<%-- 5. About --%>
<section class="dsec">
  <h2>About the property</h2>
  <c:choose>
    <c:when test="${not empty s.description}">
      <div class="about clamp" id="about"><p class="desc"><c:out value="${s.description}"/></p></div>
      <button type="button" class="linkbtn" id="more" hidden>Read more</button>
    </c:when>
    <c:otherwise><p>The owner has not added a description.</p></c:otherwise>
  </c:choose>
</section>

<%-- 6. Room sharing options --%>
<section class="dsec">
  <h2>Room-sharing options</h2>
  <c:choose>
    <c:when test="${not empty s.rooms}">
      <div class="grid">
        <c:forEach var="r" items="${s.rooms}">
          <div class="card roomcard">
            <c:if test="${not empty r.photo_ids}"><div class="rphotos"><c:forTokens items="${r.photo_ids}" delims="," var="pid"><a href="${ctx}/img?id=${pid}" target="_blank" rel="noopener"><img class="rph" loading="lazy" alt="Room photo" src="${ctx}/img?id=${pid}"></a></c:forTokens></div></c:if>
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
</section>

<%-- 7. Location, map and nearby places --%>
<section class="dsec">
  <h2>Location and nearby places</h2>
  <div class="row">
    <a class="btn" target="_blank" rel="noopener" href="https://www.google.com/maps/dir/?api=1&amp;destination=${s.lat},${s.lng}"><i data-lucide="navigation"></i>Get directions</a>
    <c:if test="${fn:startsWith(s.maps_link, 'https://')}"><a class="btn alt" target="_blank" rel="noopener" href="<c:out value='${s.maps_link}'/>"><i data-lucide="map-pin"></i>Owner's Google Maps link</a></c:if>
    <button type="button" class="btn alt" id="myloc"><i data-lucide="locate-fixed"></i>Use my location</button>
    <input id="manual" placeholder="Or type your area or college" aria-label="Your location">
    <button type="button" class="btn alt" id="manualGo">Show distance</button>
  </div>
  <p id="distmsg" class="hint2" role="status"></p>
  <div class="tabs"><button type="button" class="btn" id="tGoogle">Google Maps</button><button type="button" class="btn alt" id="tNear">Nearby places map</button></div>
  <div id="gmap"><iframe title="PG location on Google Maps" loading="lazy" allowfullscreen referrerpolicy="no-referrer-when-downgrade" src="https://www.google.com/maps?q=${s.lat},${s.lng}&amp;z=16&amp;output=embed"></iframe></div>
  <div id="nmap" hidden><div id="vmap" data-lat="${s.lat}" data-lng="${s.lng}" data-name="<c:out value='${s.name}'/>"></div></div>
  <c:if test="${not empty s.nearby_notes}"><div class="card"><b>From the owner</b><p class="desc"><c:out value="${s.nearby_notes}"/></p></div></c:if>
  <div class="nearby" id="nearby">
    <div class="card"><h3><i data-lucide="graduation-cap"></i> Colleges</h3><ul id="n-colleges"><li>Loading&hellip;</li></ul></div>
    <div class="card"><h3><i data-lucide="bus"></i> Bus stops</h3><ul id="n-bus"><li>Loading&hellip;</li></ul></div>
    <div class="card"><h3><i data-lucide="train-front"></i> Metro stations</h3><ul id="n-metro"><li>Loading&hellip;</li></ul></div>
    <div class="card"><h3><i data-lucide="hospital"></i> Hospitals</h3><ul id="n-hospitals"><li>Loading&hellip;</li></ul></div>
  </div>
  <p class="hint2" id="nearnote">Nearby places come from OpenStreetMap and may be incomplete. Distances are straight-line.</p>
</section>

<%-- 8. Rules --%>
<section class="dsec">
  <h2>Property rules and restrictions</h2>
  <c:choose>
    <c:when test="${not empty s.rules}"><p class="desc card"><c:out value="${s.rules}"/></p></c:when>
    <c:otherwise><p>The owner has not listed any rules.</p></c:otherwise>
  </c:choose>
</section>

<%-- 9. FAQ (answers come from this listing's data) --%>
<section class="dsec">
  <h2>Frequently asked questions</h2>
  <details class="faq"><summary>What is the monthly rent?</summary>
    <p><c:choose>
      <c:when test="${not empty s.rooms}"><c:forEach var="r" items="${s.rooms}"><c:out value="${r.sharing}"/> Sharing: &#8377;<fmt:formatNumber value="${r.rent}"/> per month.<br></c:forEach></c:when>
      <c:otherwise>&#8377;<fmt:formatNumber value="${s.rent}"/> per month, as listed. Sharing details are not provided.</c:otherwise>
    </c:choose></p></details>
  <details class="faq"><summary>How much is the security deposit?</summary>
    <p><c:choose>
      <c:when test="${not empty s.rooms}"><c:forEach var="r" items="${s.rooms}"><c:out value="${r.sharing}"/> Sharing:
        <c:choose><c:when test="${empty r.deposit}">Not Provided</c:when><c:otherwise>&#8377;<fmt:formatNumber value="${r.deposit}"/><c:if test="${not empty r.deposit_refundable}"> (<c:out value="${r.deposit_refundable}"/>)</c:if></c:otherwise></c:choose><br></c:forEach></c:when>
      <c:otherwise>Not Provided. Please ask the owner.</c:otherwise>
    </c:choose></p></details>
  <details class="faq"><summary>Are rooms available now?</summary>
    <p><c:choose>
      <c:when test="${not empty s.rooms}"><c:forEach var="r" items="${s.rooms}"><c:out value="${r.sharing}"/> Sharing: <c:out value="${r.rooms_available}"/> room(s).<br></c:forEach></c:when>
      <c:otherwise>Availability is not provided. Please ask the owner.</c:otherwise>
    </c:choose></p></details>
  <details class="faq"><summary>Which facilities are included?</summary>
    <p><c:choose><c:when test="${not empty s.facilities}"><c:out value="${s.facilities}"/></c:when><c:otherwise>The owner has not listed facilities.</c:otherwise></c:choose></p></details>
  <details class="faq"><summary>Who is this PG for?</summary><p><c:out value="${s.kind}"/>.</p></details>
  <details class="faq"><summary>How do I contact the owner?</summary>
    <p>Use the Call or WhatsApp buttons below. Please visit the property in person before paying any deposit.</p></details>
</section>

<%-- 10. Owner contact --%>
<section class="dsec card" id="contact">
  <h2>Owner contact</h2>
  <p><i data-lucide="user"></i> <c:out value="${s.owner_name}" default="Owner name not provided"/></p>
  <c:choose>
    <c:when test="${not empty user}">
      <c:if test="${not empty s.owner_email}"><p><a href="mailto:<c:out value='${s.owner_email}'/>"><c:out value="${s.owner_email}"/></a></p></c:if>
      <c:if test="${not empty s.phone}">
        <p><a class="btn" href="tel:+91<c:out value='${s.phone}'/>"><i data-lucide="phone"></i>Call</a>
           <a class="btn alt" target="_blank" rel="noopener" href="https://wa.me/91<c:out value='${s.phone}'/>"><i data-lucide="message-circle"></i>WhatsApp</a></p>
      </c:if>
    </c:when>
    <c:otherwise><p><a href="${ctx}/login">Log in</a> to see the owner's phone number and email.</p></c:otherwise>
  </c:choose>
</section>

<dialog id="gdlg" aria-label="Photo viewer">
  <img id="gimg" alt="">
  <p id="gcount"></p>
  <div class="row"><button type="button" class="btn alt" id="gprev">Previous</button><button type="button" class="btn alt" id="gnext">Next</button><button type="button" class="btn" id="gclose">Close</button></div>
</dialog>
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>
<script src="${ctx}/static/geo.js"></script>
<script src="${ctx}/static/stay-view.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
