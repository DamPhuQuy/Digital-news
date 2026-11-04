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
 * Controller xử lý việc tạo mới, chỉnh sửa và xóa bộ thẻ (CRUD Deck).
 */
@WebServlet(name = "DeckManageServlet", urlPatterns = {"/decks/create", "/decks/edit", "/decks/delete"})
public class DeckManageServlet extends HttpServlet {

    private final DeckDAO deckDAO = new DeckDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        List<Category> categories = categoryDAO.findAll();
        req.setAttribute("categories", categories);

        if ("/decks/create".equals(path)) {
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/WEB-INF/views/deck/form.jsp").forward(req, resp);
        } else if ("/decks/edit".equals(path)) {
            String idParam = req.getParameter("id");
            if (idParam == null) {
                resp.sendRedirect(req.getContextPath() + "/decks");
                return;
            }
            try {
                int id = Integer.parseInt(idParam);
                Deck deck = deckDAO.findById(id, null);
                if (deck == null) {
                    resp.sendRedirect(req.getContextPath() + "/decks?error=not_found");
                    return;
                }
                req.setAttribute("isEdit", true);
                req.setAttribute("deck", deck);
                req.getRequestDispatcher("/WEB-INF/views/deck/form.jsp").forward(req, resp);
            } catch (NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/decks");
            }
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

        if ("/decks/delete".equals(path)) {
            handleDelete(req, resp, currentUser);
        } else if ("/decks/create".equals(path)) {
            handleCreate(req, resp, currentUser);
        } else if ("/decks/edit".equals(path)) {
            handleUpdate(req, resp, currentUser);
        }
    }

    private void handleCreate(HttpServletRequest req, HttpServletResponse resp, User currentUser) throws ServletException, IOException {
        String title = req.getParameter("title");
        String categoryIdParam = req.getParameter("categoryId");
        String description = req.getParameter("description");
        String level = req.getParameter("level");
        boolean isPublic = "on".equalsIgnoreCase(req.getParameter("isPublic")) || "true".equalsIgnoreCase(req.getParameter("isPublic"));

        if (title == null || title.trim().isEmpty() || categoryIdParam == null) {
            req.setAttribute("errorMessage", "Vui lòng nhập tên bộ thẻ và chọn danh mục phù hợp!");
            req.setAttribute("categories", categoryDAO.findAll());
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/WEB-INF/views/deck/form.jsp").forward(req, resp);
            return;
        }

        Deck deck = new Deck();
        deck.setTitle(title.trim());
        deck.setCategoryId(Integer.parseInt(categoryIdParam));
        deck.setUserId(currentUser.getId());
        deck.setDescription(description != null ? description.trim() : "");
        deck.setLevel(level != null ? level : "Intermediate");
        deck.setPublic(isPublic);

        boolean success = deckDAO.create(deck);
        if (success) {
            resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + deck.getId() + "&message=created");
        } else {
            req.setAttribute("errorMessage", "Không thể tạo bộ thẻ. Vui lòng thử lại!");
            req.setAttribute("categories", categoryDAO.findAll());
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/WEB-INF/views/deck/form.jsp").forward(req, resp);
        }
    }

    private void handleUpdate(HttpServletRequest req, HttpServletResponse resp, User currentUser) throws ServletException, IOException {
        String idParam = req.getParameter("id");
        String title = req.getParameter("title");
        String categoryIdParam = req.getParameter("categoryId");
        String description = req.getParameter("description");
        String level = req.getParameter("level");
        boolean isPublic = "on".equalsIgnoreCase(req.getParameter("isPublic")) || "true".equalsIgnoreCase(req.getParameter("isPublic"));

        try {
            int id = Integer.parseInt(idParam);
            Deck existingDeck = deckDAO.findById(id, null);
            if (existingDeck == null) {
                resp.sendRedirect(req.getContextPath() + "/decks");
                return;
            }

            // Kiểm tra quyền sửa
            if (!currentUser.isAdmin() && existingDeck.getUserId() != currentUser.getId()) {
                resp.sendRedirect(req.getContextPath() + "/decks?error=unauthorized");
                return;
            }

            existingDeck.setTitle(title.trim());
            existingDeck.setCategoryId(Integer.parseInt(categoryIdParam));
            existingDeck.setDescription(description != null ? description.trim() : "");
            existingDeck.setLevel(level);
            existingDeck.setPublic(isPublic);

            deckDAO.update(existingDeck);
            resp.sendRedirect(req.getContextPath() + "/decks/detail?id=" + id + "&message=updated");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/decks?error=failed");
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp, User currentUser) throws IOException {
        String idParam = req.getParameter("id");
        try {
            int id = Integer.parseInt(idParam);
            Deck existingDeck = deckDAO.findById(id, null);
            if (existingDeck != null && (currentUser.isAdmin() || existingDeck.getUserId() == currentUser.getId())) {
                deckDAO.delete(id);
            }
        } catch (Exception ignored) {}
        resp.sendRedirect(req.getContextPath() + "/decks?message=deleted");
    }
}
