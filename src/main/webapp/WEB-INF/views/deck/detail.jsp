<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="${deck.title} - Chi tiết bộ thẻ" />
</jsp:include>

<!-- Thông báo nếu có -->
<c:if test="${param.message eq 'card_added'}">
  <div class="alert-box success"><span>Đã thêm thẻ từ vựng mới thành công!</span></div>
</c:if>
<c:if test="${param.message eq 'card_updated'}">
  <div class="alert-box success"><span>Đã cập nhật từ vựng thành công!</span></div>
</c:if>
<c:if test="${param.message eq 'card_deleted'}">
  <div class="alert-box info"><span>Đã xóa thẻ từ vựng.</span></div>
</c:if>
<c:if test="${param.warning eq 'empty_deck'}">
  <div class="alert-box warning"><span>Bộ thẻ này hiện chưa có từ vựng nào. Hãy thêm từ vựng để bắt đầu học.</span></div>
</c:if>
<c:if test="${param.warning eq 'min_cards_required'}">
  <div class="alert-box warning"><span>Bộ thẻ cần tối thiểu 4 từ vựng để tạo bài kiểm tra trắc nghiệm 4 đáp án.</span></div>
</c:if>

<!-- Header bộ thẻ tối giản -->
<div style="background: var(--bg-surface); border: 1px solid var(--border); border-radius: var(--radius-md); padding: 28px 32px; margin-bottom: 32px; box-shadow: var(--shadow-card);">
  <div style="display: flex; align-items: flex-start; justify-content: space-between; gap: 24px; flex-wrap: wrap;">
    <div style="flex: 1; min-width: 300px;">
      <div style="display: flex; gap: 10px; align-items: center; margin-bottom: 12px;">
        <div class="level-tag ${deck.level eq 'Beginner' ? 'level-beginner' : (deck.level eq 'Advanced' ? 'level-advanced' : 'level-intermediate')}">
          <span class="level-dot"></span>
          <span>${deck.level}</span>
        </div>
        <span style="color: var(--border);">&bull;</span>
        <span style="font-size: 12.5px; color: var(--text-secondary); font-weight: 500;">
          ${deck.categoryName}
        </span>
      </div>

      <h1 style="font-size: 26px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main); margin-bottom: 10px;">${deck.title}</h1>
      <p style="color: var(--text-secondary); font-size: 14.5px; margin-bottom: 20px; line-height: 1.6; max-width: 680px;">${deck.description}</p>

      <div style="display: flex; gap: 20px; font-size: 12.5px; color: var(--text-muted); font-family: var(--font-mono);">
        <span><strong style="color: var(--text-main);">${deck.cardCount}</strong> thẻ từ vựng</span>
        <span>&bull;</span>
        <span>Tác giả: <strong style="color: var(--text-main); font-family: var(--font-sans);">${deck.authorName}</strong></span>
        <span>&bull;</span>
        <span>${deck.createdAt}</span>
      </div>
    </div>

    <!-- Cụm nút hành động -->
    <div style="display: flex; flex-direction: column; gap: 8px; min-width: 190px;">
      <a href="${pageContext.request.contextPath}/study?deckId=${deck.id}" class="btn btn-primary" style="justify-content: center;">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <polygon points="5 3 19 12 5 21 5 3"></polygon>
        </svg>
        <span>Học Flashcard</span>
      </a>

      <a href="${pageContext.request.contextPath}/quiz?deckId=${deck.id}" class="btn btn-secondary" style="justify-content: center;">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
          <polyline points="14 2 14 8 20 8"></polyline>
          <line x1="16" y1="13" x2="8" y2="13"></line>
          <line x1="16" y1="17" x2="8" y2="17"></line>
          <polyline points="10 9 9 9 8 9"></polyline>
        </svg>
        <span>Làm trắc nghiệm</span>
      </a>

      <c:if test="${canManage}">
        <div style="display: flex; gap: 6px; margin-top: 6px; padding-top: 10px; border-top: 1px solid var(--border-subtle);">
          <a href="${pageContext.request.contextPath}/cards/create?deckId=${deck.id}" class="btn btn-secondary btn-sm" style="flex: 1;">
            + Thêm từ
          </a>
          <a href="${pageContext.request.contextPath}/decks/edit?id=${deck.id}" class="btn btn-ghost btn-sm">
            Sửa
          </a>
          <form action="${pageContext.request.contextPath}/decks/delete" method="POST" style="display: inline;"
                onsubmit="return confirm('Bạn có chắc chắn muốn xóa bộ thẻ này không? Toàn bộ từ vựng bên trong cũng sẽ bị xóa!');">
            <input type="hidden" name="id" value="${deck.id}">
            <button type="submit" class="btn btn-danger btn-sm">Xóa</button>
          </form>
        </div>
      </c:if>
    </div>
  </div>
</div>

<!-- Tiêu đề danh sách từ vựng -->
<div class="section-header">
  <div>
    <h2 class="section-title">Danh sách từ vựng</h2>
    <p style="font-size: 13px; color: var(--text-muted); margin-top: 2px;">Tất cả từ ngữ, phiên âm quốc tế và câu ngữ cảnh trong bộ thẻ</p>
  </div>
  <c:if test="${canManage}">
    <a href="${pageContext.request.contextPath}/cards/create?deckId=${deck.id}" class="btn btn-primary btn-sm">
      + Thêm từ mới
    </a>
  </c:if>
</div>

<!-- Bảng từ vựng thanh lịch -->
<div class="table-wrap">
  <table class="clean-table">
    <thead>
      <tr>
        <th style="width: 48px; text-align: center;">#</th>
        <th style="width: 220px;">Từ vựng & Phát âm</th>
        <th style="width: 100px;">Loại</th>
        <th>Nghĩa tiếng Việt</th>
        <th>Ngữ cảnh ví dụ</th>
        <c:if test="${canManage}">
          <th style="width: 90px; text-align: center;">Thao tác</th>
        </c:if>
      </tr>
    </thead>
    <tbody>
      <c:choose>
        <c:when test="${empty cards}">
          <tr>
            <td colspan="${canManage ? 6 : 5}" style="text-align: center; padding: 36px; color: var(--text-muted);">
              Chưa có thẻ từ vựng nào trong bộ thẻ này. Hãy nhấn "Thêm từ mới" ở góc trên.
            </td>
          </tr>
        </c:when>
        <c:otherwise>
          <c:forEach var="card" items="${cards}" varStatus="status">
            <tr>
              <td style="color: var(--text-muted); font-size: 12.5px; font-family: var(--font-mono); text-align: center;">
                ${status.index + 1}
              </td>
              <td>
                <div style="display: flex; align-items: center; gap: 8px;">
                  <strong style="font-size: 15px; color: var(--text-main); font-weight: 600;">${card.word}</strong>
                  <button type="button" class="btn-sound" onclick="speakWord('${card.word}')" title="Nghe phát âm chuẩn (US)">
                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                      <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon>
                      <path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"></path>
                    </svg>
                  </button>
                </div>
                <div style="font-family: var(--font-mono); font-size: 12.5px; color: var(--text-secondary); margin-top: 2px;">
                  ${card.phonetic}
                </div>
              </td>
              <td>
                <span class="type-pill">${card.wordType}</span>
              </td>
              <td>
                <div style="font-weight: 500; color: var(--text-main);">${card.meaning}</div>
                <c:if test="${not empty card.definition}">
                  <div style="font-size: 12px; color: var(--text-muted); margin-top: 3px; line-height: 1.4;">${card.definition}</div>
                </c:if>
              </td>
              <td style="font-size: 13px;">
                <div style="color: var(--text-secondary);">${card.example}</div>
                <div style="color: var(--text-muted); font-size: 12px; margin-top: 2px;">${card.exampleMeaning}</div>
              </td>
              <c:if test="${canManage}">
                <td style="text-align: center;">
                  <div style="display: flex; justify-content: center; gap: 4px;">
                    <a href="${pageContext.request.contextPath}/cards/edit?id=${card.id}" class="btn btn-ghost btn-sm" title="Chỉnh sửa từ">
                      <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 20h9"></path>
                        <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path>
                      </svg>
                    </a>
                    <form action="${pageContext.request.contextPath}/cards/delete" method="POST" style="display: inline;"
                          onsubmit="return confirm('Bạn có chắc chắn muốn xóa từ vựng này không?');">
                      <input type="hidden" name="id" value="${card.id}">
                      <input type="hidden" name="deckId" value="${deck.id}">
                      <button type="submit" class="btn btn-ghost btn-sm" style="color: var(--danger);" title="Xóa từ">
                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                          <polyline points="3 6 5 6 21 6"></polyline>
                          <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path>
                        </svg>
                      </button>
                    </form>
                  </div>
                </td>
              </c:if>
            </tr>
          </c:forEach>
        </c:otherwise>
      </c:choose>
    </tbody>
  </table>
</div>

<script>
function speakWord(word) {
  if (!('speechSynthesis' in window)) return;
  window.speechSynthesis.cancel();
  const u = new SpeechSynthesisUtterance(word);
  u.lang = 'en-US';
  u.rate = 0.9;
  window.speechSynthesis.speak(u);
}
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
