<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="heading" value="${article.id gt 0 ? 'Chỉnh sửa bài viết' : 'Soạn bài mới'}" />
<c:set var="pageTitle" value="${heading} · Báo điện tử" />
<%@ include file="../common/header.jsp" %>
<link rel="stylesheet" href="<c:url value='/assets/reporter.css' />">
<c:url var="listUrl" value="/reporter/articles" />
<c:url var="saveUrl" value="/reporter/save" />

<section class="reporter" aria-labelledby="reporter-title">
    <div class="reporter-heading">
        <h1 id="reporter-title"><c:out value="${heading}" /></h1>
        <a href="${listUrl}">Bài viết của tôi</a>
    </div>
    <c:if test="${not empty requestScope.error}">
        <p class="error" role="alert"><c:out value="${requestScope.error}" /></p>
    </c:if>

    <form class="reporter-form" method="post" action="${saveUrl}">
        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
        <c:if test="${article.id gt 0}"><input type="hidden" name="id" value="${article.id}"></c:if>

        <label for="reporter-title-input">Tiêu đề</label>
        <input id="reporter-title-input" name="title" required value="<c:out value='${article.title}' />">

        <label for="reporter-category">Chuyên mục</label>
        <select id="reporter-category" name="categoryId" required>
            <option value="">Chọn chuyên mục</option>
            <c:forEach var="category" items="${requestScope.categories}">
                <option value="${category.id}" ${category.id eq article.categoryId ? 'selected' : ''}><c:out value="${category.name}" /></option>
            </c:forEach>
        </select>

        <label for="reporter-summary">Tóm tắt <span class="meta">(tùy chọn)</span></label>
        <textarea id="reporter-summary" name="summary" rows="3"><c:out value="${article.summary}" /></textarea>

        <label for="reporter-image">URL ảnh <span class="meta">(tùy chọn)</span></label>
        <input id="reporter-image" name="imageUrl" type="text" inputmode="url" value="<c:out value='${article.imageUrl}' />">

        <label for="reporter-content">Nội dung</label>
        <textarea id="reporter-content" name="content" rows="12" required><c:out value="${article.content}" /></textarea>

        <div class="reporter-actions">
            <button type="submit">${article.id gt 0 ? 'Lưu thay đổi' : 'Lưu bản nháp'}</button>
            <a href="${listUrl}">Hủy</a>
        </div>
    </form>
</section>
<%@ include file="../common/footer.jsp" %>
