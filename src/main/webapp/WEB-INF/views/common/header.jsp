<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><c:out value="${pageTitle}" default="Báo điện tử"/></title>
  <link rel="stylesheet" href="<c:url value='/assets/style.css?v=vi-serif-1'/>">
</head>
<body>
<a class="skip-link" href="#noi-dung">Đến nội dung chính</a>
<header class="masthead">
  <div class="container masthead-inner">
    <a class="brand" href="<c:url value='/home'/>">Báo điện tử</a>
    <div class="masthead-actions">
      <c:choose>
        <c:when test="${empty sessionScope.currentUser}">
          <a href="<c:url value='/login'/>">Đăng nhập</a>
        </c:when>
        <c:otherwise>
          <c:choose>
            <c:when test="${sessionScope.currentUser.role eq 'ADMIN'}">
              <a href="<c:url value='/admin/reviews'/>">Duyệt bài</a>
              <a href="<c:url value='/admin/categories'/>">Quản lý chuyên mục</a>
            </c:when>
            <c:otherwise>
              <a href="<c:url value='/reporter/articles'/>">Bài của tôi</a>
            </c:otherwise>
          </c:choose>
          <form action="<c:url value='/logout'/>" method="post">
            <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>">
            <button type="submit">Đăng xuất</button>
          </form>
        </c:otherwise>
      </c:choose>
    </div>
  </div>
  <nav aria-label="Chuyên mục"><div class="container links">
    <a href="<c:url value='/home'/>">Trang chủ</a>
    <c:forEach var="navCategory" items="${requestScope.categories}">
      <c:url var="navUrl" value="/home"><c:param name="categoryId" value="${navCategory.id}"/></c:url>
      <a href="<c:out value='${navUrl}'/>"><c:out value="${navCategory.name}"/></a>
    </c:forEach>
  </div></nav>
</header>
<main class="container" id="noi-dung">
