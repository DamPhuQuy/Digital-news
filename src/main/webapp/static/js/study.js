/**
 * Interactive Flashcard Study Engine
 * Quản lý lật thẻ 3D, đọc phát âm tiếng Anh bản xứ (Web Speech API),
 * hỗ trợ phím tắt và đồng bộ tiến độ học với Servlet qua AJAX.
 */
(function () {
  'use strict';

  const cards = window.FLASHCARDS_DATA || [];
  const deckId = window.DECK_ID || 0;
  const contextPath = window.CONTEXT_PATH || '';

  if (!cards || cards.length === 0) return;

  let currentIndex = 0;
  let isFlipped = false;

  // DOM Elements
  const cardElement = document.getElementById('flashcard');
  const cardInner = document.getElementById('flashcardInner');
  const progressBar = document.getElementById('studyProgressBar');
  const progressText = document.getElementById('studyProgressText');
  const btnPrev = document.getElementById('btnPrev');
  const btnNext = document.getElementById('btnNext');
  const btnFlip = document.getElementById('btnFlip');
  const btnAudio = document.getElementById('btnAudio');
  const btnAudioBack = document.getElementById('btnAudioBack');

  // Mặt trước
  const frontIndex = document.getElementById('frontIndex');
  const frontType = document.getElementById('frontType');
  const frontWord = document.getElementById('frontWord');
  const frontPhonetic = document.getElementById('frontPhonetic');
  const frontExampleEn = document.getElementById('frontExampleEn');
  const frontExampleVi = document.getElementById('frontExampleVi');

  // Mặt sau
  const backIndex = document.getElementById('backIndex');
  const backType = document.getElementById('backType');
  const backMeaning = document.getElementById('backMeaning');
  const backDefinition = document.getElementById('backDefinition');
  const backSynonyms = document.getElementById('backSynonyms');

  // Rating buttons
  const btnRateHard = document.getElementById('btnRateHard');
  const btnRateGood = document.getElementById('btnRateGood');
  const btnRateEasy = document.getElementById('btnRateEasy');

  // Speech Synthesis (Phát âm chuẩn tiếng Anh bản xứ)
  function speak(text) {
    if (!('speechSynthesis' in window)) return;
    window.speechSynthesis.cancel(); // Dừng âm thanh đang phát trước đó
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = 'en-US';
    utterance.rate = 0.9; // Tốc độ vừa phải để người học nghe rõ phiên âm
    window.speechSynthesis.speak(utterance);
  }

  // Cập nhật nội dung thẻ hiện tại
  function renderCard(index) {
    const card = cards[index];
    if (!card) return;

    // Reset trạng thái lật
    isFlipped = false;
    cardInner.classList.remove('flipped');

    // Cập nhật thông tin thẻ
    const posText = (index + 1) + ' / ' + cards.length;
    if (progressText) progressText.innerText = posText;
    if (frontIndex) frontIndex.innerText = posText;
    if (backIndex) backIndex.innerText = posText;

    const percent = Math.round(((index + 1) / cards.length) * 100);
    if (progressBar) progressBar.style.width = percent + '%';

    // Mặt trước
    if (frontWord) frontWord.innerText = card.word || '';
    if (frontPhonetic) frontPhonetic.innerText = card.phonetic || '';
    if (frontType) frontType.innerText = card.wordType || 'word';
    if (frontExampleEn) frontExampleEn.innerText = card.example || '';
    if (frontExampleVi) frontExampleVi.innerText = card.exampleMeaning || '';

    // Mặt sau
    if (backMeaning) backMeaning.innerText = card.meaning || '';
    if (backType) backType.innerText = card.wordType || 'word';
    if (backDefinition) backDefinition.innerText = card.definition || 'Không có định nghĩa mở rộng.';
    if (backSynonyms) {
      if (card.synonyms && card.synonyms.trim().length > 0) {
        backSynonyms.innerHTML = '<strong>Đồng nghĩa:</strong> ' + card.synonyms;
        backSynonyms.style.display = 'block';
      } else {
        backSynonyms.style.display = 'none';
      }
    }

    // Điều khiển trạng thái nút Prev/Next
    if (btnPrev) btnPrev.disabled = (index === 0);
    if (btnNext) btnNext.disabled = (index === cards.length - 1);
  }

  // Lật thẻ
  function toggleFlip() {
    isFlipped = !isFlipped;
    cardInner.classList.toggle('flipped', isFlipped);
  }

  // Điều hướng
  function prevCard() {
    if (currentIndex > 0) {
      currentIndex--;
      renderCard(currentIndex);
    }
  }

  function nextCard() {
    if (currentIndex < cards.length - 1) {
      currentIndex++;
      renderCard(currentIndex);
    } else {
      showCompletionNotice();
    }
  }

  // Đánh giá và lưu tiến độ
  function rateCard(rating) {
    const card = cards[currentIndex];
    if (!card) return;

    // Gửi AJAX lưu tiến độ
    const formData = new URLSearchParams();
    formData.append('cardId', card.id);
    formData.append('deckId', deckId);
    formData.append('rating', rating);

    fetch(contextPath + '/study/progress', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
      body: formData.toString()
    }).catch(function (err) {
      console.warn('Lỗi ghi nhận tiến độ:', err);
    });

    // Chuyển thẻ tiếp theo
    nextCard();
  }

  function showCompletionNotice() {
    const modal = document.getElementById('completionModal');
    if (modal) {
      modal.style.display = 'flex';
    }
  }

  // Gắn sự kiện
  if (cardElement) {
    cardElement.addEventListener('click', function (e) {
      // Không lật khi click vào nút loa
      if (e.target.closest('.btn-speaker')) return;
      toggleFlip();
    });
  }

  if (btnFlip) btnFlip.addEventListener('click', toggleFlip);
  if (btnPrev) btnPrev.addEventListener('click', prevCard);
  if (btnNext) btnNext.addEventListener('click', nextCard);

  if (btnAudio) {
    btnAudio.addEventListener('click', function (e) {
      e.stopPropagation();
      const current = cards[currentIndex];
      if (current) speak(current.word);
    });
  }

  if (btnAudioBack) {
    btnAudioBack.addEventListener('click', function (e) {
      e.stopPropagation();
      const current = cards[currentIndex];
      if (current) speak(current.word);
    });
  }

  if (btnRateHard) btnRateHard.addEventListener('click', function () { rateCard(1); });
  if (btnRateGood) btnRateGood.addEventListener('click', function () { rateCard(2); });
  if (btnRateEasy) btnRateEasy.addEventListener('click', function () { rateCard(3); });

  // Phím tắt bàn phím (Keyboard Shortcuts)
  window.addEventListener('keydown', function (e) {
    // Không bắt phím tắt khi người dùng đang gõ trong ô input/textarea
    if (['INPUT', 'TEXTAREA'].includes(e.target.tagName)) return;

    if (e.code === 'Space') {
      e.preventDefault();
      toggleFlip();
    } else if (e.code === 'ArrowRight') {
      e.preventDefault();
      nextCard();
    } else if (e.code === 'ArrowLeft') {
      e.preventDefault();
      prevCard();
    } else if (e.key === '1') {
      rateCard(1);
    } else if (e.key === '2') {
      rateCard(2);
    } else if (e.key === '3') {
      rateCard(3);
    } else if (e.key.toLowerCase() === 's') {
      const current = cards[currentIndex];
      if (current) speak(current.word);
    }
  });

  // Khởi tạo thẻ đầu tiên
  renderCard(0);

  // Tự động phát âm từ đầu tiên sau 500ms
  setTimeout(function () {
    if (cards[0]) speak(cards[0].word);
  }, 500);

})();
