<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="title" value="Home"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<section class="hero-section">
  <div class="hero-copy">
    <span class="eyebrow"><span class="eyebrow-dot"></span> YOUR CAMPUS, YOUR COMMUNITY</span>
    <h1>Your campus life,<br><span>made easier.</span></h1>
    <p class="hero-lead">Find a place to stay, discover useful student essentials and pass good resources forward — all in one student community.</p>
    <div class="hero-actions">
      <a class="btn" href="${ctx}/stays">Find a PG <span aria-hidden="true">→</span></a>
      <a class="btn alt" href="${ctx}/items">Explore resources</a>
    </div>
    <div class="hero-proof"><span class="proof-icon">✦</span><span>Made for students, shaped by your campus community.</span></div>
  </div>
  <div class="hero-visual">
    <img class="hero-photo" alt="University students spending time together on campus" src="https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=1200&q=85&auto=format&fit=crop">
    <div class="hero-float float-top"><span class="float-icon">⌂</span><span><b>Find your space</b><small>Explore nearby stays</small></span></div>
    <div class="hero-float float-bottom"><span class="float-icon resource-icon">↗</span><span><b>Share more. Spend less.</b><small>Exchange student essentials</small></span></div>
    <div class="hero-orbit" aria-hidden="true"></div>
  </div>
</section>
<section class="quick-stats" aria-label="StudentSphere activity">
  <div><strong><c:out value="${itemCount}"/></strong><span>Resources listed</span></div>
  <div><strong><c:out value="${freeCount}"/></strong><span>Free resources</span></div>
  <div><strong><c:out value="${stayCount}"/></strong><span>Places to stay</span></div>
  <p>Useful campus discoveries, all in one place.</p>
</section>
<section class="intro-section">
  <div class="section-heading"><span class="eyebrow">EXPLORE STUDENTSPHERE</span><h2>Everything you need for<br>your next campus chapter.</h2><p>Spend less time searching and more time settling into student life.</p></div>
  <div class="feature-grid">
    <a class="feature-card feature-stay" href="${ctx}/stays">
      <div class="feature-art"><img src="${ctx}/static/samples/hostel.svg" alt="Illustration of student accommodation" loading="lazy"><span class="feature-symbol">⌂</span></div>
      <div class="feature-body"><span class="feature-kicker">ACCOMMODATION</span><h3>Find a place that feels like yours.</h3><p>Explore PGs and hostels, compare options and discover stays around your campus.</p><span class="text-link">Explore PGs <b>→</b></span></div>
    </a>
    <a class="feature-card feature-resource" href="${ctx}/items">
      <div class="feature-art"><img src="${ctx}/static/samples/books.svg" alt="Illustration of books and study resources" loading="lazy"><span class="feature-symbol">↗</span></div>
      <div class="feature-body"><span class="feature-kicker">RESOURCE EXCHANGE</span><h3>Pass useful things forward.</h3><p>Find books, notes and student essentials. Sell, donate or exchange what you no longer need.</p><span class="text-link">Browse resources <b>→</b></span></div>
    </a>
  </div>
</section>
<section class="how-section">
  <div class="how-copy"><span class="eyebrow">SIMPLE BY DESIGN</span><h2>Good things happen<br>when students connect.</h2><p>StudentSphere brings everyday campus needs into one easy-to-use community space.</p></div>
  <div class="steps-grid">
    <article class="step-card"><span>01</span><h3>Explore</h3><p>Browse available stays and student resources.</p></article>
    <article class="step-card"><span>02</span><h3>Compare</h3><p>Review details and find an option that works for you.</p></article>
    <article class="step-card"><span>03</span><h3>Connect</h3><p>Contact the listing owner and make arrangements directly.</p></article>
  </div>
</section>
<section class="community-banner">
  <div><span class="eyebrow">BUILT AROUND STUDENT LIFE</span><h2>Your next useful discovery<br>could be just around the corner.</h2><p>Join a community where students help students settle in, study and share.</p></div>
  <a class="btn banner-btn" href="${ctx}/register">Join the community <span aria-hidden="true">→</span></a>
</section>
<section class="listings-section">
  <div class="section-title-row"><div><span class="eyebrow">RECENT FINDS</span><h2>Fresh on the exchange</h2><p>Useful resources shared by the student community.</p></div><a class="text-link" href="${ctx}/items">View all resources <b>→</b></a></div>
  <div class="grid"><c:forEach var="it" items="${fresh}"><%@ include file="/WEB-INF/jsp/item-card.jspf" %></c:forEach></div>
</section>
<section class="listings-section last-listings">
  <div class="section-title-row"><div><span class="eyebrow">PLACES TO CALL HOME</span><h2>Latest stays in Bengaluru</h2><p>Explore accommodation listings shared on StudentSphere.</p></div><a class="text-link" href="${ctx}/stays">View all stays <b>→</b></a></div>
  <div class="grid"><c:forEach var="s" items="${popular}"><%@ include file="/WEB-INF/jsp/stay-card.jspf" %></c:forEach></div>
</section>
<section class="gallery-section" aria-label="StudentSphere illustrations">
  <div class="section-title-row"><div><span class="eyebrow">A GLIMPSE OF CAMPUS LIFE</span><h2>Explore what matters to you</h2><p>Illustrations and sample visuals. Actual listings use owner-uploaded photographs.</p></div></div>
  <div class="stage-wrap">
    <button type="button" class="nav" id="prev" aria-label="Previous image">‹</button>
    <figure class="stage"><button type="button" id="open" aria-label="Enlarge image"><img id="stage" alt="" src="${ctx}/static/samples/pg-room.svg"></button><figcaption id="cap">Cosy PG room with a bed and study desk</figcaption></figure>
    <button type="button" class="nav" id="next" aria-label="Next image">›</button>
  </div>
  <div class="thumbs">
    <button type="button" class="shot" data-src="${ctx}/static/samples/pg-room.svg" data-cap="Cosy PG room with a bed and study desk"><img src="${ctx}/static/samples/pg-room.svg" alt="PG room illustration" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/study-desk.svg" data-cap="A quiet study corner"><img src="${ctx}/static/samples/study-desk.svg" alt="Study desk illustration" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/books.svg" data-cap="Second-hand textbooks from seniors"><img src="${ctx}/static/samples/books.svg" alt="Books illustration" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/stationery.svg" data-cap="Notebooks and stationery to share"><img src="${ctx}/static/samples/stationery.svg" alt="Stationery illustration" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/electronics.svg" data-cap="Electronics and project kits"><img src="${ctx}/static/samples/electronics.svg" alt="Electronics illustration" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/hostel.svg" data-cap="Hostels close to your campus"><img src="${ctx}/static/samples/hostel.svg" alt="Hostel illustration" loading="lazy"></button>
    <button type="button" class="shot" data-src="${ctx}/static/samples/map.svg" data-cap="Find stays near you on the map"><img src="${ctx}/static/samples/map.svg" alt="Map illustration" loading="lazy"></button>
  </div>
</section>
<dialog id="lb" aria-label="Enlarged image"><img id="lbImg" alt=""><p id="lbCap"></p><div class="row"><button type="button" class="btn alt" id="lbPrev">Previous</button><button type="button" class="btn alt" id="lbNext">Next</button><button type="button" class="btn" id="lbClose">Close</button></div></dialog>
<script src="${ctx}/static/home.js"></script>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
