<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="title" value="Login"/>
<%@ include file="/WEB-INF/jsp/header.jspf" %>
<h1>Login</h1>
<form method="post" action="${ctx}/login" class="col">
  <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
  <input name="email" type="email" placeholder="Email" maxlength="120" required value="<c:out value='${param.email}'/>">
  <input name="password" type="password" placeholder="Password" minlength="8" required>
  <button class="btn">Login</button>
</form>
<%@ include file="/WEB-INF/jsp/footer.jspf" %>
