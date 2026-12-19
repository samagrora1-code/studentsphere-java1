<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="Home"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<div class="two">
  <div>
    <p>Made by students, for students</p>
    <h1>Cheaper books. Closer rooms. One student platform.</h1>
    <p>Buy, sell, donate or swap study materials with classmates, and discover PGs and hostels near your college using your live location.</p>
    <a class="btn" href="${ctx}/stays">Find PGs near me</a> <a class="btn alt" href="${ctx}/items">Browse resources</a>
    <p><c:out value="${itemCount}"/> items listed, <c:out value="${freeCount}"/> free, <c:out value="${stayCount}"/> PGs and hostels</p>
  </div>
  <img class="hero" alt="Students on campus" src="https://images.unsplash.com/photo-1576495199011-eb94736d05d6?w=900&q=70&auto=format&fit=crop">
</div>
<section aria-label="Photo gallery">
  <h2>Take a look around</h2>
  <p><small>Sample illustrations. Real listings show photos added by students and owners. Click the big picture to enlarge it.</small></p>
  <div class="stage-wrap">
    <button type="button" class="nav" id="prev" aria-label="Previous photo">&#8249;</button>
    <figure class="stage">
      <button type="button" id="open" aria-label="Enlarge photo"><img id="stage" alt="" src="${ctx}/static/samples/pg-room.svg"></button>
      <figcaption id="cap">Cosy PG room with a bed and study desk</figcaption>
    </figure>
    <button type="button" class="nav" id="next" aria-label="Next photo">&#8250;</button>
  </div>
  <div class="thumbs">
    <button type="button" class="shot" data-src="${ctx}/static/samples/pg-room.svg" data-cap="Cosy PG room with a bed and study desk"><img src="${ctx}/static/samples/pg-room.svg" alt="Cosy PG room with a bed and study desk" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/study-desk.svg" data-cap="A quiet study corner"><img src="${ctx}/static/samples/study-desk.svg" alt="A quiet study corner" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/books.svg" data-cap="Second-hand textbooks from seniors"><img src="${ctx}/static/samples/books.svg" alt="Second-hand textbooks from seniors" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/stationery.svg" data-cap="Notebooks and stationery to share"><img src="${ctx}/static/samples/stationery.svg" alt="Notebooks and stationery to share" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/electronics.svg" data-cap="Electronics and project kits"><img src="${ctx}/static/samples/electronics.svg" alt="Electronics and project kits" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/hostel.svg" data-cap="Hostels close to your campus"><img src="${ctx}/static/samples/hostel.svg" alt="Hostels close to your campus" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/map.svg" data-cap="Find stays near you on the map"><img src="${ctx}/static/samples/map.svg" alt="Find stays near you on the map" loading="lazy"></button>
  </div>
</section>
<dialog id="lb" aria-label="Enlarged photo">
  <img id="lbImg" alt="">
  <p id="lbCap"></p>
  <div class="row"><button type="button" class="btn alt" id="lbPrev">Previous</button><button type="button" class="btn alt" id="lbNext">Next</button><button type="button" class="btn" id="lbClose">Close</button></div>
</dialog>
<h2>Browse by photo</h2>
<div class="grid tiles">
  <a class="tile" href="${ctx}/items?q=Books"><img src="${ctx}/static/samples/books.svg" alt="" loading="lazy"><span>Books</span></a>
  <a class="tile" href="${ctx}/items?q=Stationery"><img src="${ctx}/static/samples/stationery.svg" alt="" loading="lazy"><span>Stationery</span></a>
  <a class="tile" href="${ctx}/items?q=Electronics"><img src="${ctx}/static/samples/electronics.svg" alt="" loading="lazy"><span>Electronics</span></a>
  <a class="tile" href="${ctx}/stays"><img src="${ctx}/static/samples/hostel.svg" alt="" loading="lazy"><span>PGs &amp; Hostels</span></a>
</div>
<h2>How location search works</h2>
<ol class="grid">
  <li><b>Allow location</b><br>Click "Use my current location" and allow access.</li>
  <li><b>We get your coordinates</b><br>The browser reads your latitude and longitude.</li>
  <li><b>Distance is calculated</b><br>The server uses the Haversine formula.</li>
  <li><b>See them on the map</b><br>Results are sorted by distance and pinned.</li>
</ol>
<h2>Fresh on the exchange</h2>
<div class="grid"><c:forEach var="it" items="${fresh}"><%@ include file="/WEB-INF/jsp/item-card.jspf" %></c:forEach></div>
<h2>Latest stays in Bengaluru</h2>
<div class="grid"><c:forEach var="s" items="${popular}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach></div>
<script src="${ctx}/static/home.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
