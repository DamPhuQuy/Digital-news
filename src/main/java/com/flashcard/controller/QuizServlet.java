package com.flashcard.controller;

import com.flashcard.dao.DeckDAO;
import com.flashcard.dao.FlashcardDAO;
import com.flashcard.dao.QuizResultDAO;
import com.flashcard.model.Deck;
import com.flashcard.model.Flashcard;
import com.flashcard.model.QuizQuestion;
import com.flashcard.model.QuizResult;
import com.flashcard.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Controller tổ chức bài kiểm tra trắc nghiệm (Multiple Choice Vocabulary Quiz).
 */
@WebServlet(name = "QuizServlet", urlPatterns = {"/quiz", "/quiz/submit"})
public class QuizServlet extends HttpServlet {

    private final DeckDAO deckDAO = new DeckDAO();
    private final FlashcardDAO flashcardDAO = new FlashcardDAO();
    private final QuizResultDAO quizResultDAO = new QuizResultDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String deckIdParam = req.getParameter("deckId");
        if (deckIdParam == null || deckIdParam.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/decks");
            return;
        }

        try {
            int deckId = Integer.parseInt(deckIdParam);
            Deck deck = deckDAO.findById(deckId, null);
            if (deck == null) {
                resp.sendRedirect(req.getContextPath() + "/decks");
                return;
            }

            List<Flashcard> cards = flashcardDAO.findByDeckId(deckId, null);
            if (cards.size() < 4) {
                req.setAttribute("errorMessage", "Bộ thẻ cần tối thiểu 4 từ vựng để tạo bài kiểm tra trắc nghiệm!");
                resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + deckId + "&warning=min_cards_required");
                return;
            }

            // Tạo danh sách câu hỏi trắc nghiệm tự động (tối đa 10 câu)
            List<QuizQuestion> questions = generateQuestions(cards, 10);

            // Lưu danh sách câu hỏi vào Session để đối chiếu khi nộp bài
            HttpSession session = req.getSession(true);
            session.setAttribute("currentQuizQuestions_" + deckId, questions);
            session.setAttribute("quizStartTime_" + deckId, System.currentTimeMillis());

            req.setAttribute("deck", deck);
            req.setAttribute("questions", questions);
            req.getRequestDispatcher("/WEB-INF/views/study/quiz.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/decks");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/quiz/submit".equals(path)) {
            handleSubmitQuiz(req, resp);
        }
    }

    private void handleSubmitQuiz(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String deckIdParam = req.getParameter("deckId");
        if (deckIdParam == null) {
            resp.sendRedirect(req.getContextPath() + "/decks");
            return;
        }

        int deckId = Integer.parseInt(deckIdParam);
        HttpSession session = req.getSession(false);
        if (session == null) {
            resp.sendRedirect(req.getContextPath() + "/decks");
            return;
        }

        @SuppressWarnings("unchecked")
        List<QuizQuestion> questions = (List<QuizQuestion>) session.getAttribute("currentQuizQuestions_" + deckId);
        Long startTime = (Long) session.getAttribute("quizStartTime_" + deckId);

        if (questions == null || questions.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/quiz?deckId=" + deckId);
            return;
        }

        int score = 0;
        for (int i = 0; i < questions.size(); i++) {
            QuizQuestion q = questions.get(i);
            String selectedStr = req.getParameter("q_" + i);
            if (selectedStr != null) {
                try {
                    int selectedIndex = Integer.parseInt(selectedStr);
                    q.setUserSelectedIndex(selectedIndex);
                    if (q.isCorrect()) {
                        score++;
                    }
                } catch (NumberFormatException ignored) {}
            }
        }

        int timeTaken = 0;
        if (startTime != null) {
            timeTaken = (int) ((System.currentTimeMillis() - startTime) / 1000);
        }

        // Lưu kết quả vào CSDL nếu người dùng đã đăng nhập
        User currentUser = (User) session.getAttribute("currentUser");
        if (currentUser != null) {
            QuizResult qr = new QuizResult();
            qr.setUserId(currentUser.getId());
            qr.setDeckId(deckId);
            qr.setScore(score);
            qr.setTotalQuestions(questions.size());
            qr.setTimeTakenSeconds(timeTaken);
            quizResultDAO.saveResult(qr);
        }

        Deck deck = deckDAO.findById(deckId, null);

        req.setAttribute("deck", deck);
        req.setAttribute("questions", questions);
        req.setAttribute("score", score);
        req.setAttribute("totalQuestions", questions.size());
        req.setAttribute("timeTaken", timeTaken);
        req.setAttribute("percentage", (int) Math.round(((double) score / questions.size()) * 100));

        // Xóa quiz khỏi session sau khi nộp
        session.removeAttribute("currentQuizQuestions_" + deckId);
        session.removeAttribute("quizStartTime_" + deckId);

        req.getRequestDispatcher("/WEB-INF/views/study/quiz-result.jsp").forward(req, resp);
    }

    /**
     * Sinh bộ câu hỏi trắc nghiệm 4 lựa chọn từ danh sách Flashcard.
     */
    private List<QuizQuestion> generateQuestions(List<Flashcard> cards, int maxQuestions) {
        List<QuizQuestion> questions = new ArrayList<>();
        List<Flashcard> shuffledCards = new ArrayList<>(cards);
        Collections.shuffle(shuffledCards);

        int count = Math.min(shuffledCards.size(), maxQuestions);

        for (int i = 0; i < count; i++) {
            Flashcard current = shuffledCards.get(i);

            QuizQuestion q = new QuizQuestion();
            q.setCardId(current.getId());
            q.setWord(current.getWord());
            q.setPhonetic(current.getPhonetic());
            q.setWordType(current.getWordType());
            q.setPrompt("Chọn nghĩa tiếng Việt chính xác của từ vựng này:");
            q.setCorrectAnswer(current.getMeaning());
            q.setExample(current.getExample());

            // Tạo 4 phương án lựa chọn: 1 đúng + 3 sai từ các thẻ khác
            List<String> options = new ArrayList<>();
            options.add(current.getMeaning());

            List<Flashcard> pool = new ArrayList<>(cards);
            pool.remove(current);
            Collections.shuffle(pool);

            for (int p = 0; p < Math.min(3, pool.size()); p++) {
                options.add(pool.get(p).getMeaning());
            }

            // Nếu bộ thẻ ít hơn 4 từ, lấy thêm các nghĩa khác từ database
            if (options.size() < 4) {
                List<String> extraMeanings = flashcardDAO.getRandomMeanings(current.getId(), 4 - options.size());
                options.addAll(extraMeanings);
            }

            // Xáo trộn thứ tự các đáp án
            Collections.shuffle(options);
            q.setOptions(options);
            q.setCorrectIndex(options.indexOf(current.getMeaning()));

            questions.add(q);
        }

        return questions;
    }
}
