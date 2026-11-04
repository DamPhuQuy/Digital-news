<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Hồ sơ cá nhân & Tiến độ - FlashEnglish" />
</jsp:include>

<c:if test="${param.message eq 'updated'}">
  <div class="alert-box success"><span>Thông tin cá nhân đã được cập nhật thành công!</span></div>
</c:if>
<c:if test="${param.error eq 'empty_fields'}">
  <div class="alert-box danger"><span>Vui lòng điền đầy đủ họ tên và địa chỉ email!</span></div>
</c:if>

<div style="display: grid; grid-template-columns: 1fr 2fr; gap: 28px; margin-top: 8px;">
  <!-- Cột trái: Thông tin tài khoản -->
  <div>
    <div style="background: var(--bg-surface); border: 1px solid var(--border); border-radius: var(--radius-md); padding: 24px; box-shadow: var(--shadow-card); margin-bottom: 20px;">
      <div style="text-align: center; margin-bottom: 20px;">
        <div style="width: 60px; height: 60px; background: var(--bg-subtle); border: 1px solid var(--border); color: var(--text-main); border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; font-size: 22px; font-weight: 700; margin-bottom: 12px; font-family: var(--font-mono);">
          ${user.fullName.substring(0, 1)}
        </div>
        <h2 style="font-size: 17px; font-weight: 700; color: var(--text-main); letter-spacing: -0.015em;">${user.fullName}</h2>
        <div style="font-size: 12.5px; color: var(--text-muted); font-family: var(--font-mono); margin-top: 2px;">@${user.username}</div>
        <div style="margin-top: 8px;">
          <span class="deck-badge ${user.admin ? 'badge-advanced' : 'badge-beginner'}">
            ${user.role}
          </span>
        </div>
      </div>

      <div style="border-top: 1px solid var(--border-subtle); padding-top: 16px; font-size: 12.5px; color: var(--text-secondary); display: flex; flex-direction: column; gap: 8px;">
        <div>
          <span style="color: var(--text-muted);">Email:</span>
          <strong style="color: var(--text-main); font-weight: 500; margin-left: 4px;">${user.email}</strong>
        </div>
        <div>
          <span style="color: var(--text-muted);">Tham gia:</span>
          <span style="font-family: var(--font-mono); margin-left: 4px;">${user.createdAt}</span>
        </div>
      </div>
    </div>

    <!-- Cập nhật thông tin -->
    <div style="background: var(--bg-surface); border: 1px solid var(--border); border-radius: var(--radius-md); padding: 22px; box-shadow: var(--shadow-card);">
      <h3 style="font-size: 15px; font-weight: 600; margin-bottom: 16px; color: var(--text-main);">Cập nhật tài khoản</h3>
      <form action="${pageContext.request.contextPath}/profile" method="POST">
        <div class="form-field">
          <label class="form-label" for="fullName">Họ và tên</label>
          <input type="text" id="fullName" name="fullName" class="form-input" value="${user.fullName}" required>
        </div>
        <div class="form-field">
          <label class="form-label" for="email">Địa chỉ Email</label>
          <input type="email" id="email" name="email" class="form-input" value="${user.email}" required>
        </div>
        <button type="submit" class="btn btn-primary btn-sm" style="width: 100%; margin-top: 8px;">
          Lưu thay đổi
        </button>
      </form>
    </div>
  </div>

  <!-- Cột phải: Thống kê & Lịch sử học tập -->
  <div>
    <div class="section-header">
      <h2 class="section-title">Tiến độ ghi nhớ</h2>
    </div>

    <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 32px;">
      <div class="stat-box" style="border-left: 2px solid var(--success);">
        <div class="stat-number" style="color: var(--success);">${stats.mastered}</div>
        <div class="stat-label">Từ đã thuộc</div>
      </div>
      <div class="stat-box" style="border-left: 2px solid var(--warning);">
        <div class="stat-number" style="color: var(--warning);">${stats.learning}</div>
        <div class="stat-label">Từ đang ôn</div>
      </div>
      <div class="stat-box" style="border-left: 2px solid var(--primary);">
        <div class="stat-number" style="color: var(--text-main);">${stats.totalStudied}</div>
        <div class="stat-label">Tổng từ tiếp cận</div>
      </div>
    </div>

    <!-- Lịch sử trắc nghiệm gần đây -->
    <div class="section-header">
      <h2 class="section-title">Lịch sử bài kiểm tra</h2>
    </div>

    <div class="table-wrap">
      <table class="clean-table">
        <thead>
          <tr>
            <th>Bộ thẻ kiểm tra</th>
            <th style="width: 90px; text-align: center;">Điểm số</th>
            <th style="width: 100px; text-align: center;">Tỷ lệ</th>
            <th style="width: 80px; text-align: center;">Thời gian</th>
            <th style="width: 140px; text-align: right;">Ngày làm bài</th>
          </tr>
        </thead>
        <tbody>
          <c:choose>
            <c:when test="${empty recentQuizzes}">
              <tr>
                <td colspan="5" style="text-align: center; padding: 28px; color: var(--text-muted);">
                  Bạn chưa thực hiện bài kiểm tra trắc nghiệm nào.
                </td>
              </tr>
            </c:when>
            <c:otherwise>
              <c:forEach var="quiz" items="${recentQuizzes}">
                <tr>
                  <td>
                    <a href="${pageContext.request.contextPath}/decks/detail?id=${quiz.deckId}" style="font-weight: 500;">
                      ${quiz.deckTitle}
                    </a>
                  </td>
                  <td style="text-align: center; font-family: var(--font-mono); font-weight: 600; color: var(--text-main);">
                    ${quiz.score} / ${quiz.totalQuestions}
                  </td>
                  <td style="text-align: center;">
                    <span class="deck-badge ${quiz.percentage >= 80 ? 'badge-beginner' : (quiz.percentage >= 50 ? 'badge-intermediate' : 'badge-advanced')}">
                      ${quiz.percentage}%
                    </span>
                  </td>
                  <td style="text-align: center; color: var(--text-secondary); font-family: var(--font-mono); font-size: 12.5px;">
                    ${quiz.timeTakenSeconds}s
                  </td>
                  <td style="color: var(--text-muted); font-size: 12px; font-family: var(--font-mono); text-align: right;">
                    ${quiz.createdAt}
                  </td>
                </tr>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </tbody>
      </table>
    </div>
  </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
