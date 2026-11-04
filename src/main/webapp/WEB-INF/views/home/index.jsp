<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="FlashEnglish - Nền tảng học từ vựng tiếng Anh qua Flashcard" />
</jsp:include>

<!-- Thông báo nếu có -->
<c:if test="${param.message eq 'welcome'}">
  <div class="alert-box success">
    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
      <polyline points="20 6 9 17 4 12"></polyline>
    </svg>
    <span>Chào mừng bạn đến với FlashEnglish! Hãy chọn một bộ thẻ bên dưới để bắt đầu học.</span>
  </div>
</c:if>

<!-- Minimalist Hero Section -->
<section class="hero-wrap">
  <div class="hero-tagline">
    <span>Spaced Repetition &bull; Active Recall</span>
  </div>

  <h1 class="hero-title">
    Ghi nhớ từ vựng tiếng Anh chủ động và lâu dài.
  </h1>

  <p class="hero-desc">
    Phương pháp thẻ lật thông minh kết hợp chu kỳ lặp lại ngắt quãng,
    tích hợp phát âm chuẩn bản xứ và bài kiểm tra trắc nghiệm củng cố kiến thức.
  </p>

  <div class="hero-cta">
    <a href="${pageContext.request.contextPath}/decks" class="btn btn-primary btn-lg">
      <span>Khám phá bộ thẻ</span>
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <line x1="5" y1="12" x2="19" y2="12"></line>
        <polyline points="12 5 19 12 12 19"></polyline>
      </svg>
    </a>
    <c:if test="${empty sessionScope.currentUser}">
      <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary btn-lg">
        Tạo tài khoản học viên
      </a>
    </c:if>
  </div>

  <!-- Minimalist Metrics Row -->
  <div class="metrics-row">
    <div class="metric-item">
      <span class="metric-number">${totalCards}</span>
      <span class="metric-label">Từ vựng</span>
    </div>
    <div class="metric-divider"></div>
    <div class="metric-item">
      <span class="metric-number">${totalDecks}</span>
      <span class="metric-label">Bộ thẻ chủ đề</span>
    </div>
    <div class="metric-divider"></div>
    <div class="metric-item">
      <span class="metric-number">
        <c:choose>
          <c:when test="${not empty userStats}">${userStats.mastered}</c:when>
          <c:otherwise>100%</c:otherwise>
        </c:choose>
      </span>
      <span class="metric-label">
        <c:choose>
          <c:when test="${not empty userStats}">Đã thuộc</c:when>
          <c:otherwise>Miễn phí học</c:otherwise>
        </c:choose>
      </span>
    </div>
    <div class="metric-divider"></div>
    <div class="metric-item">
      <span class="metric-number">${totalUsers}</span>
      <span class="metric-label">Học viên</span>
    </div>
  </div>
</section>

<!-- Bộ lọc danh mục dạng Line Switcher -->
<div class="section-header">
  <h2 class="section-title">Bộ thẻ đề xuất</h2>
  <a href="${pageContext.request.contextPath}/decks" style="font-size: 13px; font-weight: 500; color: var(--text-secondary);">
    Xem toàn bộ kho thẻ &rarr;
  </a>
</div>

<div class="category-tabs">
  <a href="${pageContext.request.contextPath}/decks" class="cat-tab active">Tất cả</a>
  <c:forEach var="cat" items="${categories}">
    <a href="${pageContext.request.contextPath}/decks?category=${cat.id}" class="cat-tab">
      ${cat.name}
    </a>
  </c:forEach>
</div>

<!-- Lưới hiển thị các bộ thẻ -->
<div class="deck-grid">
  <c:forEach var="deck" items="${featuredDecks}">
    <div class="deck-card">
      <div>
        <div class="deck-card-head">
          <div class="level-tag ${deck.level eq 'Beginner' ? 'level-beginner' : (deck.level eq 'Advanced' ? 'level-advanced' : 'level-intermediate')}">
            <span class="level-dot"></span>
            <span>${deck.level}</span>
          </div>
          <span class="deck-category-badge">${deck.categoryName}</span>
        </div>

        <h3 class="deck-title">${deck.title}</h3>
        <p class="deck-desc">${deck.description}</p>
      </div>

      <div>
        <c:if test="${not empty sessionScope.currentUser}">
          <div style="display: flex; justify-content: space-between; font-size: 11px; color: var(--text-muted); margin-bottom: 5px; font-family: var(--font-mono);">
            <span>Tiến độ</span>
            <span>${deck.progressPercent}% (${deck.masteredCount}/${deck.cardCount} từ)</span>
          </div>
          <div class="deck-progress-track">
            <div class="deck-progress-bar" style="width: ${deck.progressPercent}%;"></div>
          </div>
        </c:if>

        <div class="deck-card-foot">
          <div class="deck-card-count">
            <span>${deck.cardCount} thẻ từ</span>
          </div>

          <div class="deck-actions-cluster">
            <a href="${pageContext.request.contextPath}/study?deckId=${deck.id}" class="btn btn-primary btn-sm">
              Học thẻ
            </a>
            <a href="${pageContext.request.contextPath}/quiz?deckId=${deck.id}" class="btn btn-secondary btn-sm" title="Làm bài kiểm tra trắc nghiệm">
              Thi
            </a>
            <a href="${pageContext.request.contextPath}/decks/detail?id=${deck.id}" class="btn btn-ghost btn-sm" title="Xem danh sách từ">
              Chi tiết
            </a>
          </div>
        </div>
      </div>
    </div>
  </c:forEach>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
