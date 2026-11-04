<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Đăng nhập - FlashEnglish" />
</jsp:include>

<div class="form-panel" style="margin-top: 36px; max-width: 440px;">
  <div style="margin-bottom: 24px; text-align: center;">
    <h1 style="font-size: 22px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main);">Đăng nhập tài khoản</h1>
    <p style="color: var(--text-secondary); font-size: 13.5px; margin-top: 4px;">
      Tiếp tục học từ vựng và đồng bộ tiến độ ghi nhớ cá nhân
    </p>
  </div>

  <c:if test="${not empty errorMessage}">
    <div class="alert-box danger">
      <span>${errorMessage}</span>
    </div>
  </c:if>

  <c:if test="${param.message eq 'logged_out'}">
    <div class="alert-box info">
      <span>Bạn đã đăng xuất an toàn khỏi hệ thống.</span>
    </div>
  </c:if>

  <c:if test="${param.message eq 'auth_required'}">
    <div class="alert-box warning">
      <span>Vui lòng đăng nhập để truy cập tính năng này.</span>
    </div>
  </c:if>

  <form action="${pageContext.request.contextPath}/login" method="POST">
    <div class="form-field">
      <label class="form-label" for="username">Tên đăng nhập hoặc Email</label>
      <input type="text" id="username" name="username" class="form-input"
             value="${username}" placeholder="Ví dụ: student hoặc admin" required autofocus>
    </div>

    <div class="form-field">
      <label class="form-label" for="password">Mật khẩu</label>
      <input type="password" id="password" name="password" class="form-input"
             placeholder="Nhập mật khẩu..." required>
    </div>

    <div style="margin: 18px 0; font-size: 12px; color: var(--text-secondary); background: var(--bg-subtle); padding: 12px 14px; border-radius: var(--radius-sm); border: 1px solid var(--border-subtle); line-height: 1.6;">
      <div style="font-weight: 600; color: var(--text-main); margin-bottom: 4px;">Tài khoản thử nghiệm sẵn có:</div>
      <div>&bull; Sinh viên: <code style="font-family: var(--font-mono); color: var(--text-main);">student</code> / Mật khẩu: <code style="font-family: var(--font-mono); color: var(--text-main);">123456</code></div>
      <div>&bull; Quản trị: <code style="font-family: var(--font-mono); color: var(--text-main);">admin</code> / Mật khẩu: <code style="font-family: var(--font-mono); color: var(--text-main);">admin123</code></div>
    </div>

    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 10px; justify-content: center;">
      Đăng nhập
    </button>
  </form>

  <div style="text-align: center; margin-top: 20px; font-size: 13.5px; color: var(--text-secondary);">
    Chưa có tài khoản?
    <a href="${pageContext.request.contextPath}/register" style="font-weight: 600; color: var(--text-main); text-decoration: underline; text-underline-offset: 3px;">Đăng ký ngay</a>
  </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
