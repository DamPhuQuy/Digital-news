<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="${article.title}" />
<c:set var="isPublished" value="${article.status eq 'PUBLISHED'}" />
<c:url var="backUrl" value="/admin/reviews"><c:param name="status" value="${article.status}" /></c:url>
<c:url var="historyUrl" value="/admin/history"><c:param name="id" value="${article.id}" /></c:url>
<c:url var="returnUrl" value="${isPublished ? '/admin/unpublish' : '/admin/reject'}" />
<%@ include file="../common/header.jsp" %>
<p><a href="${backUrl}">← ${isPublished ? 'Bài đã đăng' : 'Bài chờ duyệt'}</a></p>
<article class="card">
  <h1><c:out value="${article.title}" /></h1>
  <p class="meta">
    <c:out value="${article.authorName}" /> · <c:out value="${article.categoryName}" />
    <c:if test="${not empty article.publishedAt}">
      · <fmt:formatDate value="${article.publishedAt}" pattern="dd/MM/yyyy HH:mm" />
    </c:if>
  </p>
  <c:if test="${not empty article.summary}"><p class="summary"><c:out value="${article.summary}" /></p></c:if>
  <c:if test="${not empty article.imageUrl}">
    <c:url var="imageUrl" value="${article.imageUrl}" /><img src="<c:out value='${imageUrl}' />" alt="" referrerpolicy="no-referrer">
  </c:if>
  <div class="article-content"><c:out value="${article.content}" /></div>
</article>
<p><a href="${historyUrl}">Lịch sử duyệt bài</a></p>
<section class="review-actions" aria-labelledby="review-action-heading">
  <h2 id="review-action-heading">Quyết định biên tập</h2>
  <c:if test="${not empty requestScope.error}">
    <p class="error" id="reason-error" role="alert"><c:out value="${requestScope.error}" /></p>
  </c:if>
  <c:if test="${not isPublished}">
    <form action="<c:url value='/admin/publish' />" method="post">
      <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
      <input type="hidden" name="id" value="${article.id}">
      <button type="submit">Duyệt và đăng</button>
    </form>
  </c:if>
  <form class="editor-form" action="${returnUrl}" method="post">
    <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
    <input type="hidden" name="id" value="${article.id}">
    <label for="review-reason">${isPublished ? 'Lý do gỡ bài' : 'Lý do trả bài'}</label>
    <textarea id="review-reason" name="reason" rows="4" required
              aria-invalid="${not empty requestScope.error}"
              aria-describedby="${empty requestScope.error ? 'reason-help' : 'reason-error reason-help'}"><c:out value="${requestScope.submittedReason}" /></textarea>
    <small id="reason-help" class="meta">Tối đa 500 ký tự. Lý do được lưu cho tác giả.</small>
    <button type="submit">${isPublished ? 'Gỡ bài' : 'Trả bài'}</button>
  </form>
</section>
<%@ include file="../common/footer.jsp" %>
