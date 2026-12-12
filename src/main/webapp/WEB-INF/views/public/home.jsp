<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>
<h1>Tin mới</h1>
<c:url var="searchUrl" value="/home" />
<form class="filters" method="get" action="<c:out value='${searchUrl}' />">
    <label>Tìm theo tiêu đề
        <input type="search" name="q" value="<c:out value='${requestScope.q}' />">
    </label>
    <label>Chuyên mục
        <select name="categoryId">
            <option value="">Tất cả chuyên mục</option>
            <c:forEach var="category" items="${requestScope.categories}">
                <option value="${category.id}" ${category.id eq requestScope.categoryId ? 'selected' : ''}><c:out value="${category.name}" /></option>
            </c:forEach>
        </select>
    </label>
    <button class="button" type="submit">Tìm bài</button>
</form>
<c:if test="${empty requestScope.articles}"><p>Không tìm thấy bài viết.</p></c:if>
<div class="cards">
    <c:forEach var="story" items="${requestScope.articles}">
        <c:url var="detailUrl" value="/article"><c:param name="id" value="${story.id}" /></c:url>
        <article class="card">
            <c:if test="${not empty story.imageUrl}"><c:url var="imageUrl" value="${story.imageUrl}" /><img loading="lazy" src="<c:out value='${imageUrl}' />" alt=""></c:if>
            <h2><a href="<c:out value='${detailUrl}' />"><c:out value="${story.title}" /></a></h2>
            <p class="meta"><fmt:formatDate value="${story.publishedAt}" pattern="dd/MM/yyyy HH:mm" /></p>
            <p class="summary"><c:out value="${story.summary}" /></p>
        </article>
    </c:forEach>
</div>
<c:if test="${requestScope.totalPages gt 1}">
    <nav class="pagination" aria-label="Phân trang">
        <c:if test="${requestScope.page gt 1}">
            <c:url var="prevPageUrl" value="/home">
                <c:param name="q" value="${requestScope.q}" />
                <c:param name="categoryId" value="${requestScope.categoryId}" />
                <c:param name="page" value="${requestScope.page - 1}" />
            </c:url>
            <a rel="prev" href="<c:out value='${prevPageUrl}' />">Trang trước</a>
        </c:if>
        <span>Trang ${requestScope.page} / ${requestScope.totalPages}</span>
        <c:if test="${requestScope.page lt requestScope.totalPages}">
            <c:url var="nextPageUrl" value="/home">
                <c:param name="q" value="${requestScope.q}" />
                <c:param name="categoryId" value="${requestScope.categoryId}" />
                <c:param name="page" value="${requestScope.page + 1}" />
            </c:url>
            <a rel="next" href="<c:out value='${nextPageUrl}' />">Trang sau</a>
        </c:if>
    </nav>
</c:if>
<%@ include file="../common/footer.jsp" %>
