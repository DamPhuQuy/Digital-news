package vn.news.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.news.model.bo.CategoryBO;
import vn.news.model.bo.PublicArticleBO;

@WebServlet("/home")
public class HomeServlet extends HttpServlet {
    private final CategoryBO categories = new CategoryBO();
    private final PublicArticleBO articles = new PublicArticleBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        String q = req.getParameter("q");
        if (q == null) q = "";
        String rawCategory = req.getParameter("categoryId");
        Long categoryId = null;
        if (rawCategory != null && !rawCategory.isEmpty()) {
            try {
                categoryId = Long.valueOf(rawCategory);
            } catch (NumberFormatException e) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            if (categoryId < 1) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
        }
        long page = 1;
        String rawPage = req.getParameter("page");
        if (rawPage != null && !rawPage.isEmpty()) {
            try {
                page = Long.parseLong(rawPage);
            } catch (NumberFormatException ignored) {
                // Use the first page for a malformed page parameter.
            }
        }
        try {
            long totalPages = articles.countPages(q, categoryId);
            page = Math.max(1, Math.min(page, totalPages));
            req.setAttribute("articles", totalPages == 0 ? List.of() : articles.search(q, categoryId, page));
            req.setAttribute("page", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("categories", categories.findAll());
            req.setAttribute("categoryId", categoryId);
            req.setAttribute("q", q);
        } catch (SQLException e) {
            throw new ServletException("Không thể tải danh sách bài viết.", e);
        }
        req.getRequestDispatcher("/WEB-INF/views/public/home.jsp").forward(req, resp);
    }
}
