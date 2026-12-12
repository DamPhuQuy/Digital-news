<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Lịch sử bài viết · Báo điện tử" />
<%@ include file="header.jsp" %>
<c:choose>
  <c:when test="${requestScope.adminHistory}">
    <c:url var="backUrl" value="/admin/reviews" />
  </c:when>
  <c:otherwise>
    <c:url var="backUrl" value="/reporter/articles" />
  </c:otherwise>
</c:choose>
<p><a href="${backUrl}">← Danh sách bài viết</a></p>
<section class="article-history" aria-labelledby="history-title">
  <h1 id="history-title">Lịch sử bài viết #<c:out value="${requestScope.articleId}" /></h1>
  <c:choose>
    <c:when test="${empty requestScope.events}"><p>Chưa có hoạt động duyệt bài.</p></c:when>
    <c:otherwise>
      <ol class="history-timeline">
        <c:forEach var="event" items="${requestScope.events}">
          <li>
            <p class="history-transition">
              <c:out value="${event.fromStatus.label}" />
              → <c:out value="${event.toStatus.label}" />
            </p>
            <p class="meta"><c:out value="${event.actorName}" /> · <fmt:formatDate value="${event.occurredAt}" pattern="dd/MM/yyyy HH:mm:ss" /></p>
            <c:if test="${not empty event.reason}"><p class="history-reason"><c:out value="${event.reason}" /></p></c:if>
          </li>
        </c:forEach>
      </ol>
    </c:otherwise>
  </c:choose>
</section>
<%@ include file="footer.jsp" %>
