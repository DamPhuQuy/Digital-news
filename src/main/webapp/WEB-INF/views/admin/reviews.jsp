<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Duyệt bài · Báo điện tử" />
<%@ include file="../common/header.jsp" %>
<c:url var="pendingUrl" value="/admin/reviews" />
<c:url var="publishedUrl" value="/admin/reviews"><c:param name="status" value="PUBLISHED" /></c:url>
<h1>Duyệt bài</h1>
<nav class="review-tabs" aria-label="Trạng thái bài viết">
  <a href="${pendingUrl}" aria-current="${requestScope.status eq 'PENDING' ? 'page' : 'false'}">Chờ duyệt</a>
  <a href="${publishedUrl}" aria-current="${requestScope.status eq 'PUBLISHED' ? 'page' : 'false'}">Bài đã đăng</a>
</nav>
<c:if test="${not empty requestScope.error}">
  <p class="error" role="alert"><c:out value="${requestScope.error}" /></p>
</c:if>
<c:choose>
  <c:when test="${empty requestScope.articles}">
    <p>${requestScope.status eq 'PUBLISHED' ? 'Chưa có bài đã đăng.' : 'Không có bài chờ duyệt.'}</p>
  </c:when>
  <c:otherwise>
    <ul class="review-list">
      <c:forEach var="item" items="${requestScope.articles}">
        <c:url var="previewUrl" value="/admin/preview"><c:param name="id" value="${item.id}" /></c:url>
        <li>
          <h2><a href="${previewUrl}"><c:out value="${item.title}" /></a></h2>
          <p class="meta"><c:out value="${item.authorName}" /> · <c:out value="${item.categoryName}" /></p>
        </li>
      </c:forEach>
    </ul>
  </c:otherwise>
</c:choose>
<%@ include file="../common/footer.jsp" %>
