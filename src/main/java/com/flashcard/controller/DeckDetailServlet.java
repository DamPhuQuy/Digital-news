package com.flashcard.controller;

import com.flashcard.dao.DeckDAO;
import com.flashcard.dao.FlashcardDAO;
import com.flashcard.model.Deck;
import com.flashcard.model.Flashcard;
import com.flashcard.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * Controller hiển thị chi tiết một bộ thẻ: Danh sách các thẻ từ vựng và tùy chọn học/kiểm tra.
 */
@WebServlet(name = "DeckDetailServlet", urlPatterns = {"/decks/detail"})
public class DeckDetailServlet extends HttpServlet {

    private final DeckDAO deckDAO = new DeckDAO();
    private final FlashcardDAO flashcardDAO = new FlashcardDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idParam = req.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/decks");
            return;
        }

        try {
            int deckId = Integer.parseInt(idParam);
            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            Integer currentUserId = (currentUser != null) ? currentUser.getId() : null;

            Deck deck = deckDAO.findById(deckId, currentUserId);
            if (deck == null) {
                resp.sendRedirect(req.getContextPath() + "/decks?error=not_found");
                return;
            }

            List<Flashcard> cards = flashcardDAO.findByDeckId(deckId, currentUserId);

            boolean canManage = false;
            if (currentUser != null) {
                canManage = currentUser.isAdmin() || currentUser.getId() == deck.getUserId();
            }

            req.setAttribute("deck", deck);
            req.setAttribute("cards", cards);
            req.setAttribute("canManage", canManage);

            req.getRequestDispatcher("/WEB-INF/views/deck/detail.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/decks");
        }
    }
}
