package vn.news.controller;

import java.io.IOException;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.news.model.bean.PublishedArticle;
import vn.news.model.bo.CategoryBO;
import vn.news.model.bo.PublicArticleBO;

@WebServlet("/article")
public class ArticleDetailServlet extends HttpServlet {
    private final PublicArticleBO articles = new PublicArticleBO();
    private final CategoryBO categories = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        long id;
        try {
            id = Long.parseLong(req.getParameter("id"));
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        try {
            PublishedArticle article = id > 0 ? articles.findPublishedById(id) : null;
            if (article == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            req.setAttribute("article", article);
            req.setAttribute("categories", categories.findAll());
        } catch (SQLException e) {
            throw new ServletException("Không thể tải bài viết.", e);
        }
        req.getRequestDispatcher("/WEB-INF/views/public/detail.jsp").forward(req, resp);
    }
}
