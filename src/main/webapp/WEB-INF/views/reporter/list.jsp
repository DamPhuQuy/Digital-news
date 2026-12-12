<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Bài viết của tôi · Báo điện tử" />
<%@ include file="../common/header.jsp" %>
<link rel="stylesheet" href="<c:url value='/assets/reporter.css' />">
<c:url var="createUrl" value="/reporter/form" />
<c:url var="submitUrl" value="/reporter/submit" />
<c:url var="deleteUrl" value="/reporter/delete" />

<section class="reporter" aria-labelledby="reporter-title">
    <div class="reporter-heading">
        <h1 id="reporter-title">Bài viết của tôi</h1>
        <a class="button" href="${createUrl}">Soạn bài mới</a>
    </div>

    <c:if test="${not empty requestScope.notice}">
        <p class="reporter-notice" role="status"><c:out value="${requestScope.notice}" /></p>
    </c:if>
    <c:if test="${not empty requestScope.error}">
        <p class="error" role="alert"><c:out value="${requestScope.error}" /></p>
    </c:if>
    <c:if test="${empty requestScope.articles}"><p>Bạn chưa có bài viết nào.</p></c:if>

    <c:forEach var="article" items="${requestScope.articles}">
        <article class="card reporter-card">
            <div class="reporter-card-meta">
                <span class="meta"><c:out value="${article.categoryName}" /></span>
                <span class="reporter-status status-${article.status}"><c:out value="${article.status.label}" /></span>
            </div>
            <h2><c:out value="${article.title}" /></h2>
            <c:url var="historyUrl" value="/reporter/history"><c:param name="id" value="${article.id}" /></c:url>
            <p><a href="${historyUrl}">Lịch sử bài viết</a></p>
            <c:if test="${not empty article.summary}"><p class="summary"><c:out value="${article.summary}" /></p></c:if>
            <c:if test="${not empty article.rejectionReason}">
                <p class="reporter-reason"><strong>Lý do trả bài</strong> · <c:out value="${article.rejectionReason}" /></p>
            </c:if>
            <c:if test="${article.status.editable}">
                <c:url var="editUrl" value="/reporter/form"><c:param name="id" value="${article.id}" /></c:url>
                <div class="reporter-actions">
                    <a href="${editUrl}">Chỉnh sửa</a>
                    <form method="post" action="${submitUrl}">
                        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
                        <input type="hidden" name="id" value="${article.id}">
                        <button type="submit">Gửi duyệt</button>
                    </form>
                </div>
                <details class="reporter-delete">
                    <summary>Xóa bài</summary>
                    <form method="post" action="${deleteUrl}">
                        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
                        <input type="hidden" name="id" value="${article.id}">
                        <p>Bạn có chắc muốn xóa bài viết này?</p>
                        <button type="submit">Xác nhận xóa</button>
                    </form>
                </details>
            </c:if>
        </article>
    </c:forEach>
</section>
<%@ include file="../common/footer.jsp" %>
