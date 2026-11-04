<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Kiểm tra trắc nghiệm: ${deck.title}" />
</jsp:include>

<div style="max-width: 680px; margin: 0 auto;">
  <div style="display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; margin-bottom: 24px; flex-wrap: wrap;">
    <div>
      <a href="${pageContext.request.contextPath}/decks/detail?id=${deck.id}" style="font-size: 13px; color: var(--text-muted); font-weight: 500; display: inline-flex; align-items: center; gap: 4px;">
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <line x1="19" y1="12" x2="5" y2="12"></line>
          <polyline points="12 19 5 12 12 5"></polyline>
        </svg>
        <span>${deck.title}</span>
      </a>
      <h1 style="font-size: 22px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main); margin-top: 4px;">
        Bài kiểm tra trắc nghiệm
      </h1>
      <p style="color: var(--text-secondary); font-size: 13.5px; margin-top: 2px;">
        Gồm ${questions.size()} câu hỏi 4 đáp án. Hãy chọn nghĩa tiếng Việt chính xác nhất của từ vựng.
      </p>
    </div>

    <a href="${pageContext.request.contextPath}/study?deckId=${deck.id}" class="btn btn-secondary btn-sm">
      <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <polygon points="5 3 19 12 5 21 5 3"></polygon>
      </svg>
      <span>Quay lại ôn thẻ</span>
    </a>
  </div>

  <form id="quizForm" action="${pageContext.request.contextPath}/quiz/submit" method="POST">
    <input type="hidden" name="deckId" value="${deck.id}">

    <c:forEach var="q" items="${questions}" varStatus="status">
      <div class="quiz-card">
        <div class="quiz-card-header">
          <span class="quiz-q-num">Câu ${status.index + 1} / ${questions.size()}</span>
          <span class="type-pill">${q.wordType}</span>
        </div>

        <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 6px;">
          <h3 class="quiz-target-word">${q.word}</h3>
          <span style="font-family: var(--font-mono); font-size: 13.5px; color: var(--text-secondary);">${q.phonetic}</span>
          <button type="button" class="btn-sound" onclick="speakWord('${q.word}')" title="Nghe phát âm chuẩn">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon>
              <path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"></path>
            </svg>
          </button>
        </div>

        <p style="font-size: 13px; color: var(--text-muted); margin-bottom: 14px;">
          ${q.prompt}
        </p>

        <div class="quiz-options-list">
          <c:forEach var="opt" items="${q.options}" varStatus="optStatus">
            <label class="quiz-option-label" id="label_${status.index}_${optStatus.index}">
              <input type="radio" name="q_${status.index}" value="${optStatus.index}" required>
              <span>
                <strong style="font-family: var(--font-mono); font-size: 12px; margin-right: 6px; color: var(--text-muted);">
                  ${optStatus.index eq 0 ? 'A' : (optStatus.index eq 1 ? 'B' : (optStatus.index eq 2 ? 'C' : 'D'))}.
                </strong>
                ${opt}
              </span>
            </label>
          </c:forEach>
        </div>
      </div>
    </c:forEach>

    <div style="text-align: center; margin: 32px 0;">
      <button type="submit" class="btn btn-primary btn-lg" style="min-width: 220px;">
        Hoàn thành &amp; Nộp bài
      </button>
    </div>
  </form>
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
