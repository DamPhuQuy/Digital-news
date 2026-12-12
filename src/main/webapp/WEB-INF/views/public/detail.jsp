<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="${article.title}" />
<%@ include file="../common/header.jsp" %>
<article class="card">
    <h1><c:out value="${article.title}" /></h1>
    <p class="meta"><c:out value="${article.categoryName}" /> · <c:out value="${article.authorName}" /> · <fmt:formatDate value="${article.publishedAt}" pattern="dd/MM/yyyy HH:mm" /></p>
    <c:if test="${not empty article.summary}"><p class="summary"><c:out value="${article.summary}" /></p></c:if>
    <c:if test="${not empty article.imageUrl}"><c:url var="imageUrl" value="${article.imageUrl}" /><img src="<c:out value='${imageUrl}' />" alt=""></c:if>
    <div class="article-content"><c:out value="${article.content}" /></div>
</article>
<%@ include file="../common/footer.jsp" %>
