<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Duyệt bài · Báo điện tử" />
<%@ include file="../common/header.jsp" %>
<c:url var="pendingUrl" value="/admin/reviews" />
<c:url var="publishedUrl" value="/admin/reviews"><c:param name="status" value="PUBLISHED" /></c:url>
<c:url var="rejectedUrl" value="/admin/reviews"><c:param name="status" value="REJECTED" /></c:url>
<h1>Duyệt bài</h1>
<nav class="review-tabs" aria-label="Trạng thái bài viết">
  <a href="${pendingUrl}" aria-current="${requestScope.status eq 'PENDING' ? 'page' : 'false'}">Chờ duyệt</a>
  <a href="${publishedUrl}" aria-current="${requestScope.status eq 'PUBLISHED' ? 'page' : 'false'}">Bài đã đăng</a>
  <a href="${rejectedUrl}" aria-current="${requestScope.status eq 'REJECTED' ? 'page' : 'false'}">Bài cần sửa</a>
</nav>
<c:if test="${not empty requestScope.error}">
  <p class="error" role="alert"><c:out value="${requestScope.error}" /></p>
</c:if>
<c:choose>
  <c:when test="${empty requestScope.articles}">
    <p>Chưa có bài ở trạng thái này.</p>
  </c:when>
  <c:otherwise>
    <ul class="review-list">
      <c:forEach var="item" items="${requestScope.articles}">
        <c:url var="previewUrl" value="/admin/preview"><c:param name="id" value="${item.id}" /></c:url>
        <c:url var="historyUrl" value="/admin/history"><c:param name="id" value="${item.id}" /></c:url>
        <li>
          <h2><a href="${item.status eq 'REJECTED' ? historyUrl : previewUrl}"><c:out value="${item.title}" /></a></h2>
          <p class="meta"><c:out value="${item.authorName}" /> · <c:out value="${item.categoryName}" /></p>
          <c:if test="${item.status ne 'REJECTED'}"><a href="${historyUrl}">Lịch sử duyệt</a></c:if>
        </li>
      </c:forEach>
    </ul>
  </c:otherwise>
</c:choose>
<%@ include file="../common/footer.jsp" %>
