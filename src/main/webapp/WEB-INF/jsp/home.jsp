<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="Home"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<section class="hero">
  <div class="hero-text">
    <span class="eyebrow">Made by students, for students</span>
    <h1>Your Campus Life, Made Easier.</h1>
    <p class="lead">Find a PG or hostel near your college, compare places on a map, and buy, sell, donate or swap books and gear with other students.</p>
    <div class="cta">
      <a class="btn lg" href="${ctx}/stays"><i data-lucide="search"></i>Find a PG</a>
      <a class="btn alt lg" href="${ctx}/items"><i data-lucide="book-open"></i>Explore Resources</a>
    </div>
    <ul class="facts">
      <li><b><c:out value="${itemCount}"/></b> resources listed</li>
      <li><b><c:out value="${freeCount}"/></b> free</li>
      <li><b><c:out value="${stayCount}"/></b> PGs and hostels</li>
    </ul>
  </div>
  <div class="hero-art">
    <figure class="art main"><span class="ph"><i data-lucide="building-2"></i></span><img src="${ctx}/static/img/hero.jpg" alt="Students in a modern hostel study room" onerror="this.remove()"></figure>
    <figure class="art"><span class="ph"><i data-lucide="book-open"></i></span><img src="${ctx}/static/img/books.jpg" alt="" onerror="this.remove()"><figcaption>Books and notes</figcaption></figure>
    <figure class="art"><span class="ph"><i data-lucide="bed-double"></i></span><img src="${ctx}/static/img/hostel.jpg" alt="" onerror="this.remove()"><figcaption>Student stays</figcaption></figure>
  </div>
</section>

<section class="sec">
  <div class="sec-head"><h2>Latest PG listings</h2><a href="${ctx}/stays">View all PGs</a></div>
  <div class="grid"><c:forEach var="s" items="${popular}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach></div>
  <c:if test="${empty popular}"><p>No PGs listed yet.</p></c:if>
</section>

<section class="sec">
  <div class="sec-head"><h2>Popular academic resources</h2><a href="${ctx}/items">View all resources</a></div>
  <div class="grid tiles">
    <a class="tile" href="${ctx}/items?q=Books"><span class="ph"><i data-lucide="book-open"></i></span><img src="${ctx}/static/img/books.jpg" alt="" loading="lazy" onerror="this.remove()"><span class="lbl">Books</span></a>
    <a class="tile" href="${ctx}/items?q=Stationery"><span class="ph"><i data-lucide="pencil"></i></span><img src="${ctx}/static/img/stationery.jpg" alt="" loading="lazy" onerror="this.remove()"><span class="lbl">Stationery</span></a>
    <a class="tile" href="${ctx}/items?q=Electronics"><span class="ph"><i data-lucide="calculator"></i></span><img src="${ctx}/static/img/electronics.jpg" alt="" loading="lazy" onerror="this.remove()"><span class="lbl">Electronics</span></a>
    <a class="tile" href="${ctx}/stays"><span class="ph"><i data-lucide="building-2"></i></span><img src="${ctx}/static/img/hostel.jpg" alt="" loading="lazy" onerror="this.remove()"><span class="lbl">PGs and hostels</span></a>
  </div>
  <h3 class="sub">Latest from students</h3>
  <div class="grid"><c:forEach var="it" items="${fresh}"><%@ include file="/WEB-INF/jsp/item-card.jspf" %></c:forEach></div>
  <c:if test="${empty fresh}"><p>No resources listed yet.</p></c:if>
</section>

<section class="sec">
  <h2>How StudentSphere works</h2>
  <ol class="steps">
    <li class="step"><span class="ico"><i data-lucide="search"></i></span><h3>Search</h3><p>Browse PGs and resources, or filter by area and price.</p></li>
    <li class="step"><span class="ico"><i data-lucide="map-pin"></i></span><h3>Compare on the map</h3><p>See where each PG is, and how far it is from you.</p></li>
    <li class="step"><span class="ico"><i data-lucide="message-circle"></i></span><h3>Contact directly</h3><p>Log in to call or WhatsApp the owner or seller.</p></li>
    <li class="step"><span class="ico"><i data-lucide="handshake"></i></span><h3>Meet and verify</h3><p>Visit a PG in person before you pay any deposit.</p></li>
  </ol>
</section>

<section class="sec band">
  <h2>A community that shares</h2>
  <div class="grid">
    <div><span class="ico"><i data-lucide="gift"></i></span><h3>Give things a second life</h3><p>Donate or exchange books, calculators and project kits.</p></div>
    <div><span class="ico"><i data-lucide="map-pin"></i></span><h3>Know where it is</h3><p>Every PG is pinned on a map by its owner.</p></div>
    <div><span class="ico"><i data-lucide="users"></i></span><h3>Student to student</h3><p>Talk to owners and sellers directly, with no middleman.</p></div>
  </div>
  <c:if test="${empty user}"><p><a class="btn" href="${ctx}/register">Join StudentSphere</a></p></c:if>
</section>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
