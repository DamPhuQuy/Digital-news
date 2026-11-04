<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="${isEdit ? 'Chỉnh sửa bộ thẻ' : 'Tạo bộ thẻ mới'} - FlashEnglish" />
</jsp:include>

<div class="form-panel" style="margin-top: 24px; max-width: 580px;">
  <div style="margin-bottom: 24px;">
    <h1 style="font-size: 22px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main);">
      ${isEdit ? 'Chỉnh sửa bộ thẻ' : 'Tạo bộ thẻ từ vựng mới'}
    </h1>
    <p style="color: var(--text-secondary); font-size: 13.5px; margin-top: 4px;">
      Tổ chức và gom nhóm các từ vựng tiếng Anh theo chủ đề mục tiêu
    </p>
  </div>

  <c:if test="${not empty errorMessage}">
    <div class="alert-box danger"><span>${errorMessage}</span></div>
  </c:if>

  <form action="${pageContext.request.contextPath}/decks/${isEdit ? 'edit' : 'create'}" method="POST">
    <c:if test="${isEdit}">
      <input type="hidden" name="id" value="${deck.id}">
    </c:if>

    <div class="form-field">
      <label class="form-label" for="title">Tên bộ thẻ *</label>
      <input type="text" id="title" name="title" class="form-input"
             value="${deck.title}" placeholder="Ví dụ: 50 từ vựng TOEIC thường gặp nhất..." required>
    </div>

    <div class="form-field">
      <label class="form-label" for="categoryId">Danh mục chủ đề *</label>
      <select id="categoryId" name="categoryId" class="form-input" required>
        <option value="">-- Chọn danh mục --</option>
        <c:forEach var="cat" items="${categories}">
          <option value="${cat.id}" ${deck.categoryId eq cat.id ? 'selected' : ''}>
            ${cat.name}
          </option>
        </c:forEach>
      </select>
    </div>

    <div class="form-field">
      <label class="form-label" for="level">Mức độ khó</label>
      <select id="level" name="level" class="form-input">
        <option value="Beginner" ${deck.level eq 'Beginner' ? 'selected' : ''}>Beginner (Cơ bản - A1/A2)</option>
        <option value="Intermediate" ${deck.level eq 'Intermediate' or empty deck.level ? 'selected' : ''}>Intermediate (Trung cấp - B1/B2)</option>
        <option value="Advanced" ${deck.level eq 'Advanced' ? 'selected' : ''}>Advanced (Nâng cao - C1/C2)</option>
      </select>
    </div>

    <div class="form-field">
      <label class="form-label" for="description">Mô tả bộ thẻ</label>
      <textarea id="description" name="description" class="form-input" rows="3"
                placeholder="Giới thiệu mục tiêu hoặc phạm vi từ vựng của bộ thẻ này...">${deck.description}</textarea>
    </div>

    <div class="form-field" style="display: flex; align-items: center; gap: 8px;">
      <input type="checkbox" id="isPublic" name="isPublic" ${deck.public or empty deck ? 'checked' : ''} style="accent-color: var(--primary);">
      <label for="isPublic" style="font-size: 13.5px; cursor: pointer; user-select: none; color: var(--text-main);">
        Công khai cho tất cả mọi người cùng học
      </label>
    </div>

    <div style="display: flex; align-items: center; justify-content: flex-end; gap: 10px; margin-top: 24px; padding-top: 16px; border-top: 1px solid var(--border-subtle);">
      <a href="${pageContext.request.contextPath}/decks" class="btn btn-secondary">Hủy bỏ</a>
      <button type="submit" class="btn btn-primary">
        ${isEdit ? 'Lưu thay đổi' : 'Tạo bộ thẻ'}
      </button>
    </div>
  </form>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
