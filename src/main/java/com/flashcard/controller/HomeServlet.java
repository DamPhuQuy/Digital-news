package com.flashcard.controller;

import com.flashcard.dao.CategoryDAO;
import com.flashcard.dao.DeckDAO;
import com.flashcard.dao.FlashcardDAO;
import com.flashcard.dao.StudyProgressDAO;
import com.flashcard.dao.UserDAO;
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
import java.util.Map;

/**
 * Controller xử lý trang chủ (Homepage).
 */
@WebServlet(name = "HomeServlet", urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final DeckDAO deckDAO = new DeckDAO();
    private final FlashcardDAO flashcardDAO = new FlashcardDAO();
    private final UserDAO userDAO = new UserDAO();
    private final StudyProgressDAO progressDAO = new StudyProgressDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        Integer currentUserId = (currentUser != null) ? currentUser.getId() : null;

        // Lấy danh mục và các bộ thẻ nổi bật
        List<Category> categories = categoryDAO.findAll();
        List<Deck> featuredDecks = deckDAO.findAll(null, null, currentUserId);

        // Giới hạn hiển thị 6 bộ thẻ tiêu biểu trên trang chủ
        if (featuredDecks.size() > 6) {
            featuredDecks = featuredDecks.subList(0, 6);
        }

        // Thống kê tổng quan hệ thống
        int totalCards = flashcardDAO.countCards();
        int totalDecks = deckDAO.countDecks();
        int totalUsers = userDAO.countUsers();

        req.setAttribute("categories", categories);
        req.setAttribute("featuredDecks", featuredDecks);
        req.setAttribute("totalCards", totalCards);
        req.setAttribute("totalDecks", totalDecks);
        req.setAttribute("totalUsers", totalUsers);

        // Nếu học viên đã đăng nhập, lấy thêm tiến độ cá nhân
        if (currentUserId != null) {
            Map<String, Integer> userStats = progressDAO.getUserStats(currentUserId);
            req.setAttribute("userStats", userStats);
        }

        req.getRequestDispatcher("/WEB-INF/views/home/index.jsp").forward(req, resp);
    }
}
