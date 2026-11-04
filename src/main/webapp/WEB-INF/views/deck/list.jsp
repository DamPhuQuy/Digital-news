<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="Kho từ vựng & Bộ thẻ - FlashEnglish" />
</jsp:include>

<!-- Header & Thao tác tạo bộ thẻ -->
<div style="display: flex; align-items: flex-start; justify-content: space-between; flex-wrap: wrap; gap: 16px; margin-bottom: 24px;">
  <div>
    <h1 style="font-size: 24px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main);">Kho từ vựng Flashcard</h1>
    <p style="color: var(--text-secondary); font-size: 14px; margin-top: 4px;">Khám phá các bộ thẻ theo chủ đề TOEIC, IELTS, IT và giao tiếp hàng ngày</p>
  </div>

  <c:if test="${not empty sessionScope.currentUser}">
    <a href="${pageContext.request.contextPath}/decks/create" class="btn btn-primary">
      <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <line x1="12" y1="5" x2="12" y2="19"></line>
        <line x1="5" y1="12" x2="19" y2="12"></line>
      </svg>
      <span>Tạo bộ thẻ mới</span>
    </a>
  </c:if>
</div>

<!-- Thanh tìm kiếm tối giản -->
<div style="background: var(--bg-surface); border: 1px solid var(--border); border-radius: var(--radius-md); padding: 14px 16px; margin-bottom: 20px;">
  <form action="${pageContext.request.contextPath}/decks" method="GET" style="display: flex; gap: 10px; align-items: center; flex-wrap: wrap;">
    <c:if test="${not empty selectedCategory}">
      <input type="hidden" name="category" value="${selectedCategory}">
    </c:if>
    <div style="flex: 1; min-width: 240px; position: relative; display: flex; align-items: center;">
      <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--text-muted)" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="position: absolute; left: 12px;">
        <circle cx="11" cy="11" r="8"></circle>
        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
      </svg>
      <input type="text" name="q" value="${searchKeyword}" class="form-input" style="padding-left: 36px;"
             placeholder="Tìm kiếm bộ thẻ theo tiêu đề hoặc mô tả kiến thức...">
    </div>
    <button type="submit" class="btn btn-secondary">Tìm kiếm</button>
    <c:if test="${not empty searchKeyword or not empty selectedCategory}">
      <a href="${pageContext.request.contextPath}/decks" class="btn btn-ghost" style="font-size: 13px;">Xóa bộ lọc</a>
    </c:if>
  </form>
</div>

<!-- Bộ lọc danh mục dạng Line Switcher -->
<div class="category-tabs">
  <a href="${pageContext.request.contextPath}/decks${not empty searchKeyword ? '?q='.concat(searchKeyword) : ''}"
     class="cat-tab ${empty selectedCategory ? 'active' : ''}">
    Tất cả danh mục
  </a>
  <c:forEach var="cat" items="${categories}">
    <a href="${pageContext.request.contextPath}/decks?category=${cat.id}${not empty searchKeyword ? '&q='.concat(searchKeyword) : ''}"
       class="cat-tab ${selectedCategory eq cat.id ? 'active' : ''}">
      ${cat.name}
    </a>
  </c:forEach>
</div>

<!-- Lưới danh sách bộ thẻ -->
<c:choose>
  <c:when test="${empty decks}">
    <div style="text-align: center; padding: 48px 20px; background: #fff; border: 1px dashed var(--border); border-radius: var(--radius-md);">
      <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 12px;">Không tìm thấy bộ thẻ nào phù hợp với điều kiện tìm kiếm.</p>
      <a href="${pageContext.request.contextPath}/decks" class="btn btn-secondary btn-sm">Xem tất cả bộ thẻ</a>
    </div>
  </c:when>
  <c:otherwise>
    <div class="deck-grid">
      <c:forEach var="deck" items="${decks}">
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
                <span>Tiến độ ghi nhớ</span>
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
  </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
