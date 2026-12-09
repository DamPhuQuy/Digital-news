package vn.news.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import vn.news.model.bean.User;
import vn.news.model.bo.ReporterArticleBO.ArticleNotFoundException;
import vn.news.model.bo.CategoryBO;
import vn.news.model.bo.ReviewBO;

@WebServlet({"/admin/history", "/reporter/history"})
public class HistoryServlet extends HttpServlet {
    private final ReviewBO reviews = new ReviewBO();
    private final CategoryBO categories = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        long articleId;
        try {
            articleId = Long.parseLong(req.getParameter("id"));
            if (articleId <= 0) throw new NumberFormatException();
        } catch (NumberFormatException ex) {
            res.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã bài viết không hợp lệ.");
            return;
        }

        User viewer = (User) req.getSession(false).getAttribute("currentUser");
        try {
            req.setAttribute("events", reviews.history(articleId, viewer));
            req.setAttribute("categories", categories.findAll());
            req.setAttribute("articleId", articleId);
            req.setAttribute("adminHistory", "/admin/history".equals(req.getServletPath()));
            req.getRequestDispatcher("/WEB-INF/views/common/history.jsp").forward(req, res);
        } catch (ArticleNotFoundException ex) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Không thể tải lịch sử duyệt bài.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setHeader("Allow", "GET, HEAD");
        res.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
