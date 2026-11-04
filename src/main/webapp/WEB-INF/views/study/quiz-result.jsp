<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Kết quả bài kiểm tra - FlashEnglish" />
</jsp:include>

<div style="max-width: 680px; margin: 0 auto;">
  <!-- Thẻ điểm số tổng quan tối giản -->
  <div style="background: var(--bg-surface); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 36px 32px; text-align: center; margin-bottom: 32px; box-shadow: var(--shadow-card);">
    <div style="width: 48px; height: 48px; background: ${percentage >= 80 ? 'var(--success-light)' : (percentage >= 50 ? 'var(--warning-light)' : 'var(--danger-light)')}; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; margin-bottom: 16px;">
      <c:choose>
        <c:when test="${percentage >= 80}">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="var(--success)" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
            <polyline points="22 4 12 14.01 9 11.01"></polyline>
          </svg>
        </c:when>
        <c:otherwise>
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="${percentage >= 50 ? 'var(--warning)' : 'var(--danger)'}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="10"></circle>
            <line x1="12" y1="8" x2="12" y2="12"></line>
            <line x1="12" y1="16" x2="12.01" y2="16"></line>
          </svg>
        </c:otherwise>
      </c:choose>
    </div>

    <h1 style="font-size: 22px; font-weight: 700; letter-spacing: -0.02em; color: var(--text-main); margin-bottom: 4px;">
      Kết quả bài kiểm tra trắc nghiệm
    </h1>
    <p style="color: var(--text-secondary); font-size: 13.5px; margin-bottom: 28px;">
      Bộ thẻ: <strong>${deck.title}</strong>
    </p>

    <!-- Metrics Row -->
    <div style="display: flex; justify-content: center; align-items: center; gap: 32px; margin-bottom: 32px;">
      <div>
        <div style="font-family: var(--font-mono); font-size: 32px; font-weight: 700; color: ${percentage >= 80 ? 'var(--success)' : (percentage >= 50 ? 'var(--warning)' : 'var(--danger)')};">
          ${score} / ${totalQuestions}
        </div>
        <div style="font-size: 11px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.04em; margin-top: 2px;">
          Số câu đúng
        </div>
      </div>

      <div style="width: 1px; height: 32px; background: var(--border);"></div>

      <div>
        <div style="font-family: var(--font-mono); font-size: 32px; font-weight: 700; color: var(--text-main);">
          ${percentage}%
        </div>
        <div style="font-size: 11px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.04em; margin-top: 2px;">
          Tỷ lệ chính xác
        </div>
      </div>

      <div style="width: 1px; height: 32px; background: var(--border);"></div>

      <div>
        <div style="font-family: var(--font-mono); font-size: 32px; font-weight: 700; color: var(--text-secondary);">
          ${timeTaken}s
        </div>
        <div style="font-size: 11px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.04em; margin-top: 2px;">
          Thời gian làm bài
        </div>
      </div>
    </div>

    <!-- Hành động sau bài thi -->
    <div style="display: flex; justify-content: center; gap: 10px; flex-wrap: wrap;">
      <a href="${pageContext.request.contextPath}/quiz?deckId=${deck.id}" class="btn btn-primary btn-sm">
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <polyline points="23 4 23 10 17 10"></polyline>
          <path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"></path>
        </svg>
        <span>Làm lại bài thi</span>
      </a>
      <a href="${pageContext.request.contextPath}/study?deckId=${deck.id}" class="btn btn-secondary btn-sm">
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <polygon points="5 3 19 12 5 21 5 3"></polygon>
        </svg>
        <span>Ôn Flashcard</span>
      </a>
      <a href="${pageContext.request.contextPath}/decks/detail?id=${deck.id}" class="btn btn-ghost btn-sm">
        Chi tiết bộ thẻ
      </a>
    </div>
  </div>

  <!-- Chi tiết từng câu hỏi & Đối chiếu đáp án -->
  <div class="section-header">
    <h2 class="section-title">Chi tiết câu trả lời (${totalQuestions} câu)</h2>
  </div>

  <c:forEach var="q" items="${questions}" varStatus="status">
    <div class="quiz-card" style="border-left: 3px solid ${q.correct ? 'var(--success)' : 'var(--danger)'};">
      <div class="quiz-card-header">
        <span class="quiz-q-num">Câu ${status.index + 1}</span>
        <span class="deck-badge ${q.correct ? 'badge-beginner' : 'badge-advanced'}">
          ${q.correct ? 'Chính xác' : 'Chưa đúng'}
        </span>
      </div>

      <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 12px;">
        <h3 class="quiz-target-word">${q.word}</h3>
        <span style="font-family: var(--font-mono); font-size: 13.5px; color: var(--text-secondary);">${q.phonetic}</span>
        <span class="type-pill">${q.wordType}</span>
      </div>

      <div class="quiz-options-list">
        <c:forEach var="opt" items="${q.options}" varStatus="optStatus">
          <c:set var="isThisCorrect" value="${optStatus.index eq q.correctIndex}" />
          <c:set var="isThisUserChoice" value="${optStatus.index eq q.userSelectedIndex}" />

          <div class="quiz-option-label ${isThisCorrect ? 'correct' : (isThisUserChoice and not q.correct ? 'wrong' : '')}" style="cursor: default;">
            <span>
              <strong style="font-family: var(--font-mono); font-size: 12px; margin-right: 6px;">
                ${optStatus.index eq 0 ? 'A' : (optStatus.index eq 1 ? 'B' : (optStatus.index eq 2 ? 'C' : 'D'))}.
              </strong>
              ${opt}
              <c:if test="${isThisCorrect}">
                <span style="color: var(--success); font-size: 12px; font-weight: 600; margin-left: 8px;">(Đáp án đúng)</span>
              </c:if>
              <c:if test="${isThisUserChoice and not isThisCorrect}">
                <span style="color: var(--danger); font-size: 12px; font-weight: 600; margin-left: 8px;">(Bạn đã chọn)</span>
              </c:if>
            </span>
          </div>
        </c:forEach>
      </div>

      <c:if test="${not empty q.example}">
        <div style="margin-top: 14px; padding: 10px 14px; background: var(--bg-subtle); border-radius: var(--radius-sm); font-size: 13px; color: var(--text-secondary);">
          <strong style="color: var(--text-main);">Ví dụ:</strong> ${q.example}
        </div>
      </c:if>
    </div>
  </c:forEach>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
