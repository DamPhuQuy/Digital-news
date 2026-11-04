<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Học Flashcard: ${deck.title}" />
</jsp:include>

<div class="study-canvas">
  <!-- Top navigation bar -->
  <div class="study-top-nav">
    <div>
      <a href="${pageContext.request.contextPath}/decks/detail?id=${deck.id}" style="font-size: 13px; color: var(--text-muted); font-weight: 500; display: inline-flex; align-items: center; gap: 4px;">
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <line x1="19" y1="12" x2="5" y2="12"></line>
          <polyline points="12 19 5 12 12 5"></polyline>
        </svg>
        <span>${deck.title}</span>
      </a>
      <h1 style="font-size: 20px; font-weight: 700; letter-spacing: -0.02em; color: var(--text-main); margin-top: 4px;">
        Phiên học Flashcard
      </h1>
    </div>

    <div style="display: flex; align-items: center; gap: 8px;">
      <a href="${pageContext.request.contextPath}/quiz?deckId=${deck.id}" class="btn btn-secondary btn-sm">
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
          <polyline points="14 2 14 8 20 8"></polyline>
        </svg>
        <span>Trắc nghiệm</span>
      </a>
      <form action="${pageContext.request.contextPath}/study/reset" method="POST" style="display: inline;"
            onsubmit="return confirm('Bạn có chắc muốn đặt lại tiến độ học của bộ thẻ này để ôn tập từ đầu?');">
        <input type="hidden" name="deckId" value="${deck.id}">
        <button type="submit" class="btn btn-ghost btn-sm" title="Đặt lại tiến độ học">
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="23 4 23 10 17 10"></polyline>
            <path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"></path>
          </svg>
          <span>Học lại</span>
        </button>
      </form>
    </div>
  </div>

  <!-- Thanh tiến trình học tập tối giản -->
  <div style="display: flex; align-items: center; gap: 12px; margin-bottom: 24px;">
    <div style="flex: 1;" class="study-progress-line">
      <div id="studyProgressBar" class="study-progress-fill" style="width: 0%;"></div>
    </div>
    <span id="studyProgressText" style="font-family: var(--font-mono); font-size: 12.5px; font-weight: 600; color: var(--text-secondary); min-width: 48px; text-align: right;">
      1 / ${totalCards}
    </span>
  </div>

  <!-- Flashcard 3D Interactive Container -->
  <div id="flashcard" class="card-stage study-card-box">
    <div id="flashcardInner" class="card-flipper flashcard-inner">
      <!-- MẶT TRƯỚC (Front: Từ tiếng Anh, Phát âm, Ví dụ) -->
      <div class="card-pane card-face card-front">
        <div class="card-pane-top card-hint-top">
          <span id="frontIndex" style="font-family: var(--font-mono); font-weight: 600;">1 / ${totalCards}</span>
          <span id="frontType" class="type-pill card-type-tag">word</span>
        </div>

        <div class="word-display">
          <div id="frontWord" class="word-hero card-main-word">Loading...</div>
          <div class="phonetic-row card-phonetic-wrap">
            <span id="frontPhonetic" class="card-phonetic">/.../</span>
            <button type="button" id="btnAudio" class="btn-sound btn-speaker" title="Nghe phát âm bản xứ (Nhấn S)">
              <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon>
                <path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"></path>
              </svg>
            </button>
          </div>
        </div>

        <div>
          <div class="example-quote card-example-box">
            <div id="frontExampleEn" class="en example-en">Loading example...</div>
            <div id="frontExampleVi" class="vi example-vi">Nghĩa của câu ví dụ...</div>
          </div>
          <div class="flip-hint card-flip-prompt">
            Nhấn chuột vào thẻ hoặc bấm phím <kbd>Space</kbd> để lật mặt sau
          </div>
        </div>
      </div>

      <!-- MẶT SAU (Back: Nghĩa tiếng Việt, Định nghĩa tiếng Anh, Đồng nghĩa) -->
      <div class="card-pane card-pane-back card-face card-back">
        <div class="card-pane-top card-hint-top">
          <span id="backIndex" style="font-family: var(--font-mono); font-weight: 600;">1 / ${totalCards}</span>
          <span id="backType" class="type-pill card-type-tag">word</span>
        </div>

        <div>
          <div id="backMeaning" class="meaning-hero card-meaning-title">Nghĩa tiếng Việt</div>
          <p id="backDefinition" class="definition-text card-definition">Định nghĩa chi tiết...</p>
          <div id="backSynonyms" class="synonyms-text card-synonyms" style="display: none;"></div>
        </div>

        <div style="text-align: center;">
          <button type="button" id="btnAudioBack" class="btn btn-secondary btn-sm" style="margin-bottom: 8px;">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon>
              <path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07"></path>
            </svg>
            <span>Nghe lại phát âm</span>
          </button>
          <div class="flip-hint card-flip-prompt">
            Đánh giá mức độ ghi nhớ bên dưới để chuyển sang từ tiếp theo
          </div>
        </div>
      </div>
    </div>
  </div>

  <!-- Nút điều khiển học tập -->
  <div class="study-action-bar study-controls">
    <button type="button" id="btnPrev" class="btn btn-secondary btn-sm" title="Thẻ trước (←)">
      &larr; Trước
    </button>

    <div class="rate-cluster rating-buttons">
      <button type="button" id="btnRateHard" class="rate-btn rate-hard btn-rate btn-rate-hard" title="Phím tắt: 1">
        <span>Chưa nhớ</span>
        <span class="kbd-badge sub">Khó (1)</span>
      </button>
      <button type="button" id="btnRateGood" class="rate-btn rate-good btn-rate btn-rate-good" title="Phím tắt: 2">
        <span>Đang nhớ</span>
        <span class="kbd-badge sub">Tạm ổn (2)</span>
      </button>
      <button type="button" id="btnRateEasy" class="rate-btn rate-easy btn-rate btn-rate-easy" title="Phím tắt: 3">
        <span>Đã thuộc</span>
        <span class="kbd-badge sub">Dễ (3)</span>
      </button>
    </div>

    <button type="button" id="btnNext" class="btn btn-secondary btn-sm" title="Thẻ sau (→)">
      Tiếp &rarr;
    </button>
  </div>

  <!-- Gợi ý phím tắt tối giản -->
  <div class="shortcuts-legend study-shortcuts">
    <span>Phím tắt:</span>
    <kbd>Space</kbd> Lật thẻ &bull;
    <kbd>&larr;</kbd> Trước &bull;
    <kbd>&rarr;</kbd> Sau &bull;
    <kbd>1</kbd> Khó &bull;
    <kbd>2</kbd> Tạm &bull;
    <kbd>3</kbd> Thuộc &bull;
    <kbd>S</kbd> Phát âm
  </div>
</div>

<!-- Modal hoàn thành phiên học tinh gọn -->
<div id="completionModal" style="display: none; position: fixed; inset: 0; background: rgba(0, 0, 0, 0.45); backdrop-filter: blur(4px); align-items: center; justify-content: center; z-index: 100;">
  <div style="background: #fff; border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 36px 32px; max-width: 420px; width: 90%; text-align: center; box-shadow: var(--shadow-float);">
    <div style="width: 44px; height: 44px; background: var(--bg-subtle); border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; margin-bottom: 16px;">
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="var(--primary)" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
        <polyline points="22 4 12 14.01 9 11.01"></polyline>
      </svg>
    </div>

    <h2 style="font-size: 20px; font-weight: 700; letter-spacing: -0.02em; color: var(--text-main); margin-bottom: 8px;">
      Hoàn thành phiên học!
    </h2>
    <p style="color: var(--text-secondary); font-size: 13.5px; margin-bottom: 24px; line-height: 1.55;">
      Bạn đã hoàn thành việc ôn tập toàn bộ <strong>${totalCards}</strong> từ vựng của bộ thẻ <strong>${deck.title}</strong>.
    </p>

    <div style="display: flex; flex-direction: column; gap: 8px;">
      <a href="${pageContext.request.contextPath}/quiz?deckId=${deck.id}" class="btn btn-primary" style="justify-content: center;">
        Làm bài kiểm tra trắc nghiệm
      </a>
      <a href="${pageContext.request.contextPath}/study?deckId=${deck.id}" class="btn btn-secondary" style="justify-content: center;">
        Ôn tập lại từ đầu
      </a>
      <a href="${pageContext.request.contextPath}/decks" class="btn btn-ghost" style="justify-content: center;">
        Về danh sách bộ thẻ
      </a>
    </div>
  </div>
</div>

<!-- Dữ liệu thẻ từ vựng truyền vào JS -->
<script>
  window.FLASHCARDS_DATA = ${cardsJson};
  window.DECK_ID = ${deck.id};
  window.CONTEXT_PATH = '${pageContext.request.contextPath}';
</script>
<script src="${pageContext.request.contextPath}/static/js/study.js?v=1.0.1"></script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
