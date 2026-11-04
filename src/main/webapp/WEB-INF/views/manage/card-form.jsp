<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<jsp:include page="/WEB-INF/views/common/header.jsp">
  <jsp:param name="title" value="${isEdit ? 'Chỉnh sửa thẻ từ vựng' : 'Thêm thẻ từ vựng mới'} - FlashEnglish" />
</jsp:include>

<div class="form-panel" style="margin-top: 24px; max-width: 640px;">
  <div style="margin-bottom: 24px;">
    <div style="font-size: 12.5px; color: var(--text-muted); margin-bottom: 4px;">
      Bộ thẻ: <strong style="color: var(--text-main); font-weight: 600;">${deck.title}</strong>
    </div>
    <h1 style="font-size: 22px; font-weight: 700; letter-spacing: -0.025em; color: var(--text-main);">
      ${isEdit ? 'Chỉnh sửa từ vựng' : 'Thêm từ vựng mới vào bộ thẻ'}
    </h1>
  </div>

  <c:if test="${not empty errorMessage}">
    <div class="alert-box danger"><span>${errorMessage}</span></div>
  </c:if>

  <form action="${pageContext.request.contextPath}/cards/${isEdit ? 'edit' : 'create'}" method="POST">
    <input type="hidden" name="deckId" value="${deck.id}">
    <c:if test="${isEdit}">
      <input type="hidden" name="id" value="${card.id}">
    </c:if>

    <div style="display: grid; grid-template-columns: 2fr 1fr; gap: 14px;">
      <div class="form-field">
        <label class="form-label" for="word">Từ vựng tiếng Anh *</label>
        <input type="text" id="word" name="word" class="form-input"
               value="${card.word}" placeholder="Ví dụ: Resilient" required autofocus>
      </div>

      <div class="form-field">
        <label class="form-label" for="wordType">Loại từ</label>
        <select id="wordType" name="wordType" class="form-input">
          <option value="noun" ${card.wordType eq 'noun' ? 'selected' : ''}>noun (Danh từ)</option>
          <option value="verb" ${card.wordType eq 'verb' ? 'selected' : ''}>verb (Động từ)</option>
          <option value="adjective" ${card.wordType eq 'adjective' ? 'selected' : ''}>adjective (Tính từ)</option>
          <option value="adverb" ${card.wordType eq 'adverb' ? 'selected' : ''}>adverb (Phó từ)</option>
          <option value="idiom" ${card.wordType eq 'idiom' ? 'selected' : ''}>idiom (Thành ngữ)</option>
          <option value="phrase" ${card.wordType eq 'phrase' ? 'selected' : ''}>phrase (Cụm từ)</option>
        </select>
      </div>
    </div>

    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 14px;">
      <div class="form-field">
        <label class="form-label" for="phonetic">Phiên âm IPA</label>
        <input type="text" id="phonetic" name="phonetic" class="form-input"
               value="${card.phonetic}" placeholder="Ví dụ: /rɪˈzɪliənt/">
      </div>

      <div class="form-field">
        <label class="form-label" for="synonyms">Từ đồng nghĩa (Synonyms)</label>
        <input type="text" id="synonyms" name="synonyms" class="form-input"
               value="${card.synonyms}" placeholder="Ví dụ: tough, hardy, adaptable">
      </div>
    </div>

    <div class="form-field">
      <label class="form-label" for="meaning">Nghĩa tiếng Việt *</label>
      <input type="text" id="meaning" name="meaning" class="form-input"
             value="${card.meaning}" placeholder="Ví dụ: Kiên cường, mau phục hồi sau nghịch cảnh" required>
    </div>

    <div class="form-field">
      <label class="form-label" for="definition">Định nghĩa tiếng Anh (Definition)</label>
      <textarea id="definition" name="definition" class="form-input" rows="2"
                placeholder="Ví dụ: Able to withstand or recover quickly from difficult conditions...">${card.definition}</textarea>
    </div>

    <div class="form-field">
      <label class="form-label" for="example">Câu ví dụ tiếng Anh</label>
      <input type="text" id="example" name="example" class="form-input"
             value="${card.example}" placeholder="Ví dụ: Local communities have proven remarkably resilient in the face of adversity.">
    </div>

    <div class="form-field">
      <label class="form-label" for="exampleMeaning">Dịch nghĩa câu ví dụ</label>
      <input type="text" id="exampleMeaning" name="exampleMeaning" class="form-input"
             value="${card.exampleMeaning}" placeholder="Ví dụ: Các cộng đồng địa phương đã chứng tỏ sự kiên cường đáng nể khi đối mặt với nghịch cảnh.">
    </div>

    <div style="display: flex; align-items: center; justify-content: flex-end; gap: 10px; margin-top: 24px; padding-top: 16px; border-top: 1px solid var(--border-subtle);">
      <a href="${pageContext.request.contextPath}/decks/detail?id=${deck.id}" class="btn btn-secondary">Hủy bỏ</a>
      <button type="submit" class="btn btn-primary">
        ${isEdit ? 'Lưu thay đổi' : 'Thêm từ vào bộ thẻ'}
      </button>
    </div>
  </form>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
