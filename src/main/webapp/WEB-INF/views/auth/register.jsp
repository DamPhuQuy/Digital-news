<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Đăng ký tài khoản - FlashEnglish" />
</jsp:include>

<div class="form-panel" style="margin-top: 30px; max-width: 460px;">
  <div style="margin-bottom: 24px; text-align: center;">
    <h1 style="font-size: 22px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main);">Tạo tài khoản học viên</h1>
    <p style="color: var(--text-secondary); font-size: 13.5px; margin-top: 4px;">
      Bắt đầu hành trình chinh phục từ vựng tiếng Anh mỗi ngày
    </p>
  </div>

  <c:if test="${not empty errorMessage}">
    <div class="alert-box danger">
      <span>${errorMessage}</span>
    </div>
  </c:if>

  <form action="${pageContext.request.contextPath}/register" method="POST">
    <div class="form-field">
      <label class="form-label" for="fullName">Họ và tên</label>
      <input type="text" id="fullName" name="fullName" class="form-input"
             value="${fullName}" placeholder="Ví dụ: Nguyễn Văn An" required>
    </div>

    <div class="form-field">
      <label class="form-label" for="username">Tên đăng nhập</label>
      <input type="text" id="username" name="username" class="form-input"
             value="${username}" placeholder="Tối thiểu 3 ký tự (chữ hoặc số)" required>
    </div>

    <div class="form-field">
      <label class="form-label" for="email">Địa chỉ Email</label>
      <input type="email" id="email" name="email" class="form-input"
             value="${email}" placeholder="example@email.com" required>
    </div>

    <div class="form-field">
      <label class="form-label" for="password">Mật khẩu</label>
      <input type="password" id="password" name="password" class="form-input"
             placeholder="Tối thiểu 6 ký tự..." required>
    </div>

    <div class="form-field">
      <label class="form-label" for="confirmPassword">Xác nhận mật khẩu</label>
      <input type="password" id="confirmPassword" name="confirmPassword" class="form-input"
             placeholder="Nhập lại mật khẩu..." required>
    </div>

    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 10px; justify-content: center; margin-top: 8px;">
      Tạo tài khoản
    </button>
  </form>

  <div style="text-align: center; margin-top: 20px; font-size: 13.5px; color: var(--text-secondary);">
    Đã có tài khoản?
    <a href="${pageContext.request.contextPath}/login" style="font-weight: 600; color: var(--text-main); text-decoration: underline; text-underline-offset: 3px;">Đăng nhập</a>
  </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
