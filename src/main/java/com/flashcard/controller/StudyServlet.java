package com.flashcard.controller;

import com.flashcard.dao.DeckDAO;
import com.flashcard.dao.FlashcardDAO;
import com.flashcard.dao.StudyProgressDAO;
import com.flashcard.model.Deck;
import com.flashcard.model.Flashcard;
import com.flashcard.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller phụ trách trải nghiệm học tập qua thẻ lật tương tác (Interactive Flashcard Player).
 */
@WebServlet(name = "StudyServlet", urlPatterns = {"/study", "/study/progress", "/study/reset"})
public class StudyServlet extends HttpServlet {

    private final DeckDAO deckDAO = new DeckDAO();
    private final FlashcardDAO flashcardDAO = new FlashcardDAO();
    private final StudyProgressDAO progressDAO = new StudyProgressDAO();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String deckIdParam = req.getParameter("deckId");
        if (deckIdParam == null || deckIdParam.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/decks");
            return;
        }

        try {
            int deckId = Integer.parseInt(deckIdParam);
            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Integer currentUserId = (currentUser != null) ? currentUser.getId() : null;

            Deck deck = deckDAO.findById(deckId, currentUserId);
            if (deck == null) {
                resp.sendRedirect(req.getContextPath() + "/decks?error=not_found");
                return;
            }

            List<Flashcard> cards = flashcardDAO.findByDeckId(deckId, currentUserId);
            if (cards.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + deckId + "&warning=empty_deck");
                return;
            }

            // Chuyển danh sách thẻ thành chuỗi JSON để JS phía client xử lý lật thẻ siêu mượt mà
            String cardsJson = gson.toJson(cards);

            req.setAttribute("deck", deck);
            req.setAttribute("cards", cards);
            req.setAttribute("cardsJson", cardsJson);
            req.setAttribute("totalCards", cards.size());

            req.getRequestDispatcher("/WEB-INF/views/study/flashcard.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/decks");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/study/progress".equals(path)) {
            handleSaveProgress(req, resp);
        } else if ("/study/reset".equals(path)) {
            handleResetProgress(req, resp);
        }
    }

    /**
     * AJAX Endpoint lưu đánh giá độ nhớ của học viên (1: Chưa nhớ, 2: Tạm ổn, 3: Đã thuộc).
     */
    private void handleSaveProgress(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json; charset=UTF-8");
        PrintWriter out = resp.getWriter();
        Map<String, Object> responseMap = new HashMap<>();

        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            responseMap.put("success", false);
            responseMap.put("message", "Chưa đăng nhập, tiến độ chỉ lưu tạm thời trên trình duyệt.");
            out.print(gson.toJson(responseMap));
            return;
        }

        try {
            int cardId = Integer.parseInt(req.getParameter("cardId"));
            int deckId = Integer.parseInt(req.getParameter("deckId"));
            int rating = Integer.parseInt(req.getParameter("rating"));

            String status = (rating >= 3) ? "MASTERED" : "LEARNING";
            boolean saved = progressDAO.saveOrUpdateProgress(currentUser.getId(), cardId, deckId, status, rating);

            responseMap.put("success", saved);
            responseMap.put("status", status);
            responseMap.put("rating", rating);
        } catch (Exception e) {
            responseMap.put("success", false);
            responseMap.put("error", e.getMessage());
        }

        out.print(gson.toJson(responseMap));
    }

    /**
     * Đặt lại tiến độ học của một bộ thẻ.
     */
    private void handleResetProgress(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String deckIdParam = req.getParameter("deckId");

        if (currentUser != null && deckIdParam != null) {
            try {
                int deckId = Integer.parseInt(deckIdParam);
                progressDAO.resetDeckProgress(currentUser.getId(), deckId);
                resp.sendRedirect(req.getContextPath() + "/study?deckId=" + deckId + "&message=progress_reset");
                return;
            } catch (NumberFormatException ignored) {}
        }
        resp.sendRedirect(req.getContextPath() + "/decks");
    }
}
