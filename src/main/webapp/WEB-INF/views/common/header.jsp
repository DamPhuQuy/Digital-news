<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><c:out value="${pageTitle}" default="Báo điện tử"/></title>
  <link rel="stylesheet" href="<c:url value='/assets/style.css'/>" >
</head>
<body>
<a class="skip-link" href="#noi-dung">Đến nội dung chính</a>
<header class="masthead">
  <div class="container masthead-inner">
    <a class="brand" href="<c:url value='/home'/>">Báo điện tử</a>
    <c:if test="${sessionScope.currentUser.role eq 'ADMIN'}">
      <a href="<c:url value='/admin/categories'/>">Quản lý chuyên mục</a>
    </c:if>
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
