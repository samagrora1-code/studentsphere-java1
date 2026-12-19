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
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
