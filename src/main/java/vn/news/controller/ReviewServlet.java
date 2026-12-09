package vn.news.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import vn.news.model.bean.ReviewArticle;
import vn.news.model.bean.User;
import vn.news.model.bo.CategoryBO;
import vn.news.model.bo.ReviewBO;

@WebServlet({"/admin/reviews", "/admin/preview", "/admin/publish", "/admin/reject", "/admin/unpublish"})
public class ReviewServlet extends HttpServlet {
    private final ReviewBO reviews = new ReviewBO();
    private final CategoryBO categories = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        try {
            switch (req.getServletPath()) {
                case "/admin/reviews" -> {
                    String status = req.getParameter("status");
                    showList(req, res, status == null || status.isEmpty() ? ReviewBO.PENDING : status);
                }
                case "/admin/preview" -> showPreview(req, res, articleId(req));
                default -> methodNotAllowed(res, "POST");
            }
        } catch (IllegalArgumentException ex) {
            res.sendError(HttpServletResponse.SC_BAD_REQUEST, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Không thể tải bài viết để duyệt.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/admin/reviews".equals(path) || "/admin/preview".equals(path)) {
            methodNotAllowed(res, "GET, HEAD");
            return;
        }
        long id = articleId(req);
        if (id == 0) {
            res.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã bài viết không hợp lệ.");
            return;
        }

        String reason = req.getParameter("reason");
        User actor = (User) req.getSession(false).getAttribute("currentUser");
        boolean unpublish = "/admin/unpublish".equals(path);
        try {
            boolean changed;
            try {
                changed = switch (path) {
                    case "/admin/publish" -> reviews.publish(id, actor);
                    case "/admin/reject" -> reviews.reject(id, reason, actor);
                    case "/admin/unpublish" -> reviews.unpublish(id, reason, actor);
                    default -> throw new IllegalStateException("Unexpected review path");
                };
            } catch (IllegalArgumentException ex) {
                req.setAttribute("submittedReason", reason);
                req.setAttribute("error", ex.getMessage());
                res.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                showPreview(req, res, id);
                return;
            }
            if (!changed) {
                req.setAttribute("error", "Thao tác không còn hợp lệ. Hãy kiểm tra trạng thái hiện tại của bài viết.");
                res.setStatus(HttpServletResponse.SC_CONFLICT);
                showList(req, res, unpublish ? ReviewBO.PUBLISHED : ReviewBO.PENDING);
                return;
            }
        } catch (SQLException ex) {
            throw new ServletException("Không thể cập nhật trạng thái bài viết.", ex);
        }

        String listPath = unpublish ? "/admin/reviews?status=PUBLISHED" : "/admin/reviews";
        res.sendRedirect(req.getContextPath() + listPath);
    }

    private void showList(HttpServletRequest req, HttpServletResponse res, String status)
            throws SQLException, ServletException, IOException {
        req.setAttribute("articles", reviews.findByStatus(status));
        req.setAttribute("status", status);
        req.setAttribute("categories", categories.findAll());
        req.getRequestDispatcher("/WEB-INF/views/admin/reviews.jsp").forward(req, res);
    }

    private void showPreview(HttpServletRequest req, HttpServletResponse res, long id)
            throws SQLException, ServletException, IOException {
        ReviewArticle article = id > 0 ? reviews.findPreview(id) : null;
        if (article == null) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        req.setAttribute("article", article);
        req.setAttribute("categories", categories.findAll());
        req.getRequestDispatcher("/WEB-INF/views/admin/preview.jsp").forward(req, res);
    }

    private void methodNotAllowed(HttpServletResponse res, String allow) throws IOException {
        res.setHeader("Allow", allow);
        res.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

    private long articleId(HttpServletRequest req) {
        try {
            return Math.max(0, Long.parseLong(req.getParameter("id")));
        } catch (NumberFormatException ex) {
            return 0;
        }
    }
}
