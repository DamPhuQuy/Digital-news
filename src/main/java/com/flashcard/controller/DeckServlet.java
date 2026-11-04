package com.flashcard.controller;

import com.flashcard.dao.CategoryDAO;
import com.flashcard.dao.DeckDAO;
import com.flashcard.model.Category;
import com.flashcard.model.Deck;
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
 * Controller hiển thị danh sách các bộ thẻ, hỗ trợ lọc theo danh mục và tìm kiếm từ khóa.
 */
@WebServlet(name = "DeckServlet", urlPatterns = {"/decks"})
public class DeckServlet extends HttpServlet {

    private final DeckDAO deckDAO = new DeckDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        Integer currentUserId = (currentUser != null) ? currentUser.getId() : null;

        String categoryParam = req.getParameter("category");
        String keyword = req.getParameter("q");

        Integer categoryId = null;
        if (categoryParam != null && !categoryParam.isEmpty()) {
            try {
                categoryId = Integer.parseInt(categoryParam);
            } catch (NumberFormatException ignored) {}
        }

        List<Category> categories = categoryDAO.findAll();
        List<Deck> decks = deckDAO.findAll(categoryId, keyword, currentUserId);

        req.setAttribute("categories", categories);
        req.setAttribute("decks", decks);
        req.setAttribute("selectedCategory", categoryId);
        req.setAttribute("searchKeyword", keyword);

        req.getRequestDispatcher("/WEB-INF/views/deck/list.jsp").forward(req, resp);
    }
}
