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

/**
 * Controller xử lý việc thêm, sửa, xóa thẻ từ vựng (Flashcard).
 */
@WebServlet(name = "FlashcardManageServlet", urlPatterns = {"/cards/create", "/cards/edit", "/cards/delete"})
public class FlashcardManageServlet extends HttpServlet {

    private final FlashcardDAO flashcardDAO = new FlashcardDAO();
    private final DeckDAO deckDAO = new DeckDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/cards/create".equals(path)) {
            String deckIdParam = req.getParameter("deckId");
            if (deckIdParam == null) {
                resp.sendRedirect(req.getContextPath() + "/decks");
                return;
            }
            int deckId = Integer.parseInt(deckIdParam);
            Deck deck = deckDAO.findById(deckId, null);
            req.setAttribute("deck", deck);
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/WEB-INF/views/manage/card-form.jsp").forward(req, resp);
        } else if ("/cards/edit".equals(path)) {
            String idParam = req.getParameter("id");
            if (idParam == null) {
                resp.sendRedirect(req.getContextPath() + "/decks");
                return;
            }
            int id = Integer.parseInt(idParam);
            Flashcard card = flashcardDAO.findById(id);
            if (card == null) {
                resp.sendRedirect(req.getContextPath() + "/decks");
                return;
            }
            Deck deck = deckDAO.findById(card.getDeckId(), null);
            req.setAttribute("card", card);
            req.setAttribute("deck", deck);
            req.setAttribute("isEdit", true);
            req.getRequestDispatcher("/WEB-INF/views/manage/card-form.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        if ("/cards/delete".equals(path)) {
            handleDelete(req, resp);
        } else if ("/cards/create".equals(path)) {
            handleCreate(req, resp);
        } else if ("/cards/edit".equals(path)) {
            handleUpdate(req, resp);
        }
    }

    private void handleCreate(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int deckId = Integer.parseInt(req.getParameter("deckId"));
        String word = req.getParameter("word");
        String phonetic = req.getParameter("phonetic");
        String wordType = req.getParameter("wordType");
        String meaning = req.getParameter("meaning");
        String definition = req.getParameter("definition");
        String example = req.getParameter("example");
        String exampleMeaning = req.getParameter("exampleMeaning");
        String synonyms = req.getParameter("synonyms");

        if (word == null || word.trim().isEmpty() || meaning == null || meaning.trim().isEmpty()) {
            req.setAttribute("errorMessage", "Vui lòng nhập từ tiếng Anh và nghĩa tiếng Việt!");
            req.setAttribute("deck", deckDAO.findById(deckId, null));
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/WEB-INF/views/manage/card-form.jsp").forward(req, resp);
            return;
        }

        Flashcard card = new Flashcard();
        card.setDeckId(deckId);
        card.setWord(word.trim());
        card.setPhonetic(phonetic != null ? phonetic.trim() : "");
        card.setWordType(wordType != null ? wordType.trim() : "noun");
        card.setMeaning(meaning.trim());
        card.setDefinition(definition != null ? definition.trim() : "");
        card.setExample(example != null ? example.trim() : "");
        card.setExampleMeaning(exampleMeaning != null ? exampleMeaning.trim() : "");
        card.setSynonyms(synonyms != null ? synonyms.trim() : "");

        flashcardDAO.create(card);
        resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + deckId + "&message=card_added");
    }

    private void handleUpdate(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        int deckId = Integer.parseInt(req.getParameter("deckId"));
        String word = req.getParameter("word");
        String phonetic = req.getParameter("phonetic");
        String wordType = req.getParameter("wordType");
        String meaning = req.getParameter("meaning");
        String definition = req.getParameter("definition");
        String example = req.getParameter("example");
        String exampleMeaning = req.getParameter("exampleMeaning");
        String synonyms = req.getParameter("synonyms");

        Flashcard card = flashcardDAO.findById(id);
        if (card != null) {
            card.setWord(word.trim());
            card.setPhonetic(phonetic != null ? phonetic.trim() : "");
            card.setWordType(wordType != null ? wordType.trim() : "noun");
            card.setMeaning(meaning.trim());
            card.setDefinition(definition != null ? definition.trim() : "");
            card.setExample(example != null ? example.trim() : "");
            card.setExampleMeaning(exampleMeaning != null ? exampleMeaning.trim() : "");
            card.setSynonyms(synonyms != null ? synonyms.trim() : "");

            flashcardDAO.update(card);
        }
        resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + deckId + "&message=card_updated");
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String idParam = req.getParameter("id");
        String deckIdParam = req.getParameter("deckId");
        if (idParam != null && deckIdParam != null) {
            int id = Integer.parseInt(idParam);
            int deckId = Integer.parseInt(deckIdParam);
            flashcardDAO.delete(id, deckId);
            resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + deckId + "&message=card_deleted");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/decks");
    }
}
