<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="title" value="Sign up"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<h1>Sign up</h1>
<form method="post" action="${ctx}/register" class="col">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input name="name" placeholder="Your name" maxlength="60" required value="<c:out value='${param.name}'/>">
  <input name="email" type="email" placeholder="Email" maxlength="120" required value="<c:out value='${param.email}'/>">
  <input name="password" type="password" placeholder="Password" minlength="8" required>
  <button class="btn">Sign up</button>
</form>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
