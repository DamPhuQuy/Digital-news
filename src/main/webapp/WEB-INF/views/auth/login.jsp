<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng nhập · Báo điện tử" />
<%@ include file="../common/header.jsp" %>
<h1>Đăng nhập</h1>
<c:if test="${not empty requestScope.error}">
  <p class="error" role="alert"><c:out value="${requestScope.error}" /></p>
</c:if>
<form class="editor-form" action="<c:url value='/login'/>" method="post">
  <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>">
  <label for="login-email">Email</label>
  <input id="login-email" name="email" type="email" autocomplete="username" maxlength="254" required
         value="<c:out value='${requestScope.submittedEmail}'/>">
  <label for="login-password">Mật khẩu</label>
  <input id="login-password" name="password" type="password" autocomplete="current-password" maxlength="72" required>
  <button type="submit">Đăng nhập</button>
</form>
<%@ include file="../common/footer.jsp" %>
