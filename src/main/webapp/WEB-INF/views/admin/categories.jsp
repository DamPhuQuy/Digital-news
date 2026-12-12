<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản lý chuyên mục · Báo điện tử" />
<%@ include file="../common/header.jsp" %>
<c:url var="categorySaveUrl" value="/admin/categories/save" />
<c:url var="categoryDeleteUrl" value="/admin/categories/delete" />
<section class="categories-admin">
    <h1>Quản lý chuyên mục</h1>
    <c:if test="${not empty requestScope.error}">
        <p class="error" role="alert"><c:out value="${requestScope.error}" /></p>
    </c:if>
    <form class="category-editor" action="${categorySaveUrl}" method="post">
        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>" />
        <label for="category-to-edit">Chuyên mục cần đổi tên hoặc thêm mới</label>
        <select id="category-to-edit" name="id">
            <option value="">Thêm chuyên mục mới</option>
            <c:forEach var="item" items="${requestScope.categories}">
                <option value="${item.id}" ${item.id eq requestScope.selectedId ? 'selected' : ''}><c:out value="${item.name}" /></option>
            </c:forEach>
        </select>
        <label for="category-name">Tên mới</label>
        <input id="category-name" name="name" required value="<c:out value='${requestScope.submittedName}'/>" />
        <button class="button" type="submit">Lưu chuyên mục</button>
    </form>
    <h2>Danh sách chuyên mục</h2>
    <p class="meta">Chỉ có thể xóa chuyên mục chưa có bài viết.</p>
    <c:if test="${empty requestScope.categories}"><p>Chưa có chuyên mục.</p></c:if>
    <ul>
        <c:forEach var="item" items="${requestScope.categories}">
            <li>
                <form action="${categoryDeleteUrl}" method="post">
                    <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>" />
                    <input type="hidden" name="id" value="${item.id}" />
                    <span><c:out value="${item.name}" /></span>
                    <button type="submit" aria-label="Xóa chuyên mục <c:out value='${item.name}'/>">Xóa</button>
                </form>
            </li>
        </c:forEach>
    </ul>
</section>
<%@ include file="../common/footer.jsp" %>
