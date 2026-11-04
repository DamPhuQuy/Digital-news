<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<header class="site-header">
  <div class="container navbar">
    <a href="${pageContext.request.contextPath}/home" class="brand">
      <div class="brand-mark">
        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <rect x="2" y="7" width="16" height="14" rx="2"></rect>
          <path d="M6 3h14a2 2 0 0 1 2 2v12"></path>
        </svg>
      </div>
      <span>FlashEnglish</span>
    </a>

    <ul class="nav-links">
      <li>
        <a href="${pageContext.request.contextPath}/home" class="nav-link ${pageContext.request.servletPath eq '/home' or pageContext.request.servletPath eq '' ? 'active' : ''}">
          Trang chủ
        </a>
      </li>
      <li>
        <a href="${pageContext.request.contextPath}/decks" class="nav-link ${pageContext.request.servletPath eq '/decks' ? 'active' : ''}">
          Kho từ vựng
        </a>
      </li>
      <c:if test="${not empty sessionScope.currentUser}">
        <li>
          <a href="${pageContext.request.contextPath}/profile" class="nav-link ${pageContext.request.servletPath eq '/profile' ? 'active' : ''}">
            Tiến độ
          </a>
        </li>
      </c:if>
    </ul>

    <div class="nav-actions">
      <c:choose>
        <c:when test="${not empty sessionScope.currentUser}">
          <a href="${pageContext.request.contextPath}/decks/create" class="btn btn-secondary btn-sm">
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <line x1="12" y1="5" x2="12" y2="19"></line>
              <line x1="5" y1="12" x2="19" y2="12"></line>
            </svg>
            <span>Tạo bộ thẻ</span>
          </a>
          <a href="${pageContext.request.contextPath}/profile" class="btn btn-ghost btn-sm" style="font-weight: 600;">
            ${sessionScope.currentUser.fullName}
          </a>
          <a href="${pageContext.request.contextPath}/logout" class="btn btn-ghost btn-sm" style="color: var(--text-muted);" title="Đăng xuất">
            Thoát
          </a>
        </c:when>
        <c:otherwise>
          <a href="${pageContext.request.contextPath}/login" class="btn btn-ghost btn-sm">Đăng nhập</a>
          <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-sm">Bắt đầu học</a>
        </c:otherwise>
      </c:choose>
    </div>
  </div>
</header>
